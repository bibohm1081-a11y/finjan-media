-- Requires V7.0 and V7.3. Run as project owner. No access granted automatically.
begin;
create table if not exists public.finjan_contact_staff(user_id uuid primary key references auth.users(id) on delete cascade, enabled boolean not null default true);
alter table public.finjan_contact_staff enable row level security;
revoke all on public.finjan_contact_staff from public,anon,authenticated;
create table if not exists public.finjan_contact_audit(id bigint generated always as identity primary key, message_id uuid not null references public.finjan_contact_messages(id) on delete cascade, actor uuid not null, event text not null, detail jsonb not null default '{}', created_at timestamptz not null default now());
alter table public.finjan_contact_audit enable row level security;
revoke all on public.finjan_contact_audit from public,anon,authenticated;
create index if not exists contact_audit_msg on public.finjan_contact_audit(message_id,id desc);
create index if not exists contact_inbox_time on public.finjan_contact_messages(created_at desc,id);
create or replace function public.finjan_contact_staff_check() returns boolean language sql stable security definer set search_path='' as $$ select exists(select 1 from public.finjan_contact_staff where user_id=auth.uid() and enabled) $$;
create or replace function public.finjan_contact_inbox(p_search text default '',p_state text default '',p_priority text default '',p_offset int default 0) returns jsonb language plpgsql security definer set search_path='' as $$
declare result jsonb; begin
 if not public.finjan_contact_staff_check() then raise exception 'Access denied' using errcode='42501'; end if;
 if length(p_search)>200 or p_offset not between 0 and 100000 then raise exception 'Invalid filter'; end if;
 select coalesce(jsonb_agg(to_jsonb(q) order by q.created_at desc,q.id desc),'[]'::jsonb) into result from (select id,reference,sender_name,sender_email,type_label,subject,created_at,state,priority,assigned_to from public.finjan_contact_messages m where (coalesce(p_state,'')='' or m.state=p_state) and (coalesce(p_priority,'')='' or m.priority=p_priority) and (coalesce(p_search,'')='' or strpos(lower(concat_ws(' ',m.reference,m.sender_name,m.sender_email,m.subject,m.type_label)),lower(p_search))>0) order by created_at desc,id desc limit 51 offset p_offset) q;
 return result;
end $$;
create or replace function public.finjan_contact_detail(p_id uuid) returns jsonb language plpgsql security definer set search_path='' as $$
declare result jsonb; begin
 if not public.finjan_contact_staff_check() then raise exception 'Access denied' using errcode='42501'; end if;
 select to_jsonb(m)-'request_id'-'actions' into result from public.finjan_contact_messages m where id=p_id;
 if result is null then raise exception 'Message not found'; end if;
 insert into public.finjan_contact_audit(message_id,actor,event) values(p_id,auth.uid(),'view');
 return result||jsonb_build_object('attachments',(select coalesce(jsonb_agg(jsonb_build_object('name',file_name,'size',size_bytes,'scan_state',scan_state)),'[]') from public.finjan_contact_attachments where message_id=p_id),'audit',(select coalesce(jsonb_agg(to_jsonb(a) order by a.id desc),'[]') from (select id,actor,event,detail,created_at from public.finjan_contact_audit where message_id=p_id order by id desc limit 100) a));
end $$;
create or replace function public.finjan_contact_update(p_id uuid,p_state text,p_priority text,p_note text,p_reply text,p_assign_self boolean) returns void language plpgsql security definer set search_path='' as $$
declare m public.finjan_contact_messages%rowtype; next_state text; next_priority text; next_assignee uuid; begin
 if not public.finjan_contact_staff_check() then raise exception 'Access denied' using errcode='42501'; end if;
 if coalesce(length(p_note),0)>3000 or coalesce(length(p_reply),0)>3000 then raise exception 'Text too long'; end if;
 select * into m from public.finjan_contact_messages where id=p_id for update;
 if not found then raise exception 'Message not found'; end if;
 next_state:=coalesce(p_state,m.state); next_priority:=coalesce(p_priority,m.priority); next_assignee:=case when p_assign_self then auth.uid() else m.assigned_to end;
 if next_state not in ('new','review','replied','archived') or next_priority not in ('normal','important','spam') then raise exception 'Invalid status'; end if;
 if next_state='replied' and m.state<>'replied' and coalesce(btrim(p_reply),'')='' then raise exception 'Document actual reply first'; end if;
 if coalesce(btrim(p_reply),'')<>'' and next_state<>'replied' then raise exception 'Choose replied state'; end if;
 update public.finjan_contact_messages set state=next_state,priority=next_priority,assigned_to=next_assignee,internal_notes=case when coalesce(btrim(p_note),'')<>'' then concat_ws(E'\n',nullif(m.internal_notes,''),now()::text||' ['||auth.uid()::text||'] '||btrim(p_note)) else m.internal_notes end where id=p_id;
 insert into public.finjan_contact_audit(message_id,actor,event,detail) values(p_id,auth.uid(),'update',jsonb_build_object('old_state',m.state,'state',next_state,'old_priority',m.priority,'priority',next_priority,'assigned_to',next_assignee,'note',nullif(btrim(p_note),''),'external_reply',nullif(btrim(p_reply),'')));
end $$;
revoke all on function public.finjan_contact_staff_check(),public.finjan_contact_inbox(text,text,text,int),public.finjan_contact_detail(uuid),public.finjan_contact_update(uuid,text,text,text,text,boolean) from public,anon,authenticated;
grant execute on function public.finjan_contact_staff_check(),public.finjan_contact_inbox(text,text,text,int),public.finjan_contact_detail(uuid),public.finjan_contact_update(uuid,text,text,text,text,boolean) to authenticated;
commit;
