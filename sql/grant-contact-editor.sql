-- Replace the example with your verified administrator email before running.
insert into public.finjan_contact_editors(user_id)
select id from auth.users where lower(email)=lower('REPLACE_WITH_ADMIN_EMAIL') and email_confirmed_at is not null
on conflict(user_id) do update set enabled=true;
