-- Administrator only. List expired unsubmitted reservations and their stored objects.
-- Delete listed orphan objects through Supabase Storage dashboard/API, not SQL storage.objects.
select u.user_id,u.request_id,u.created_at,o.name,o.metadata->>'size' as stored_bytes
from public.finjan_contact_uploads u
cross join lateral jsonb_array_elements(u.manifest) f
left join storage.objects o on o.bucket_id='finjan-contact-private' and o.name=f->>'path'
where u.finalized_at is null and u.created_at<now()-interval '24 hours' order by u.created_at;
