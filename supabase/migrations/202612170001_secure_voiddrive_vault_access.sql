create or replace function public.entur_get_voiddrive_key(p_account text)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  secret_name text;
  secret_value text;
begin
  secret_name := case p_account
    when 'quality_240_account' then 'VOIDDRIVE_240_API_KEY'
    when 'quality_480_720_account' then 'VOIDDRIVE_480_720_API_KEY'
    else null
  end;
  if secret_name is null then raise exception 'Invalid VoidDrive account'; end if;
  select ds.decrypted_secret into secret_value
    from vault.decrypted_secrets as ds where ds.name = secret_name limit 1;
  if secret_value is null then raise exception 'VoidDrive credential is not configured'; end if;
  return secret_value;
end;
$$;
revoke all on function public.entur_get_voiddrive_key(text) from public, anon, authenticated;
grant execute on function public.entur_get_voiddrive_key(text) to service_role;
