-- Replace the email with your verified administrator login before running.
insert into public.finjan_contact_staff(user_id,enabled)
select id,true from auth.users where lower(email)=lower('REPLACE_WITH_ADMIN_EMAIL') and email_confirmed_at is not null
on conflict(user_id) do update set enabled=true
returning user_id,enabled;
