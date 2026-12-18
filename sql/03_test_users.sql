-- Riverdale Learning Hub: test logins. Run once.
-- Passwords are placeholders (CHANGE_ME). Replace each one with a real password before running; never commit real passwords.
-- Safe to re-run: removes only these six test accounts first.
delete from auth.users where email in ('admin@riverdale-hub.example','teacher@riverdale-hub.example','eyp.student@riverdale-hub.example','pyp.student@riverdale-hub.example','myp.student@riverdale-hub.example','parent@riverdale-hub.example');
do $$ declare uid uuid; begin
  uid := gen_random_uuid();
  insert into auth.users(instance_id,id,aud,role,email,encrypted_password,email_confirmed_at,raw_app_meta_data,raw_user_meta_data,created_at,updated_at,confirmation_token,recovery_token,email_change_token_new,email_change)
  values('00000000-0000-0000-0000-000000000000',uid,'authenticated','authenticated','admin@riverdale-hub.example',extensions.crypt('CHANGE_ME',extensions.gen_salt('bf')),now(),'{"provider":"email","providers":["email"]}','{}',now(),now(),'','','','');
  insert into auth.identities(id,provider_id,user_id,identity_data,provider,last_sign_in_at,created_at,updated_at)
  values(gen_random_uuid(),uid::text,uid,jsonb_build_object('sub',uid::text,'email','admin@riverdale-hub.example','email_verified',true),'email',now(),now(),now());
  insert into public.hub_profiles(user_id,role,student_id,display_name) values(uid,'admin',null,'Admin (test)');
  uid := gen_random_uuid();
  insert into auth.users(instance_id,id,aud,role,email,encrypted_password,email_confirmed_at,raw_app_meta_data,raw_user_meta_data,created_at,updated_at,confirmation_token,recovery_token,email_change_token_new,email_change)
  values('00000000-0000-0000-0000-000000000000',uid,'authenticated','authenticated','teacher@riverdale-hub.example',extensions.crypt('CHANGE_ME',extensions.gen_salt('bf')),now(),'{"provider":"email","providers":["email"]}','{}',now(),now(),'','','','');
  insert into auth.identities(id,provider_id,user_id,identity_data,provider,last_sign_in_at,created_at,updated_at)
  values(gen_random_uuid(),uid::text,uid,jsonb_build_object('sub',uid::text,'email','teacher@riverdale-hub.example','email_verified',true),'email',now(),now(),now());
  insert into public.hub_profiles(user_id,role,student_id,display_name) values(uid,'teacher',null,'Ms Anita Rao (test teacher)');
  uid := gen_random_uuid();
  insert into auth.users(instance_id,id,aud,role,email,encrypted_password,email_confirmed_at,raw_app_meta_data,raw_user_meta_data,created_at,updated_at,confirmation_token,recovery_token,email_change_token_new,email_change)
  values('00000000-0000-0000-0000-000000000000',uid,'authenticated','authenticated','eyp.student@riverdale-hub.example',extensions.crypt('CHANGE_ME',extensions.gen_salt('bf')),now(),'{"provider":"email","providers":["email"]}','{}',now(),now(),'','','','');
  insert into auth.identities(id,provider_id,user_id,identity_data,provider,last_sign_in_at,created_at,updated_at)
  values(gen_random_uuid(),uid::text,uid,jsonb_build_object('sub',uid::text,'email','eyp.student@riverdale-hub.example','email_verified',true),'email',now(),now(),now());
  insert into public.hub_profiles(user_id,role,student_id,display_name) values(uid,'student','s25','Kiaan Shetty (test EYP student)');
  uid := gen_random_uuid();
  insert into auth.users(instance_id,id,aud,role,email,encrypted_password,email_confirmed_at,raw_app_meta_data,raw_user_meta_data,created_at,updated_at,confirmation_token,recovery_token,email_change_token_new,email_change)
  values('00000000-0000-0000-0000-000000000000',uid,'authenticated','authenticated','pyp.student@riverdale-hub.example',extensions.crypt('CHANGE_ME',extensions.gen_salt('bf')),now(),'{"provider":"email","providers":["email"]}','{}',now(),now(),'','','','');
  insert into auth.identities(id,provider_id,user_id,identity_data,provider,last_sign_in_at,created_at,updated_at)
  values(gen_random_uuid(),uid::text,uid,jsonb_build_object('sub',uid::text,'email','pyp.student@riverdale-hub.example','email_verified',true),'email',now(),now(),now());
  insert into public.hub_profiles(user_id,role,student_id,display_name) values(uid,'student','s19','Reyansh Arora (test PYP student)');
  uid := gen_random_uuid();
  insert into auth.users(instance_id,id,aud,role,email,encrypted_password,email_confirmed_at,raw_app_meta_data,raw_user_meta_data,created_at,updated_at,confirmation_token,recovery_token,email_change_token_new,email_change)
  values('00000000-0000-0000-0000-000000000000',uid,'authenticated','authenticated','myp.student@riverdale-hub.example',extensions.crypt('CHANGE_ME',extensions.gen_salt('bf')),now(),'{"provider":"email","providers":["email"]}','{}',now(),now(),'','','','');
  insert into auth.identities(id,provider_id,user_id,identity_data,provider,last_sign_in_at,created_at,updated_at)
  values(gen_random_uuid(),uid::text,uid,jsonb_build_object('sub',uid::text,'email','myp.student@riverdale-hub.example','email_verified',true),'email',now(),now(),now());
  insert into public.hub_profiles(user_id,role,student_id,display_name) values(uid,'student','s1','Aarav Mehta (test MYP student)');
  uid := gen_random_uuid();
  insert into auth.users(instance_id,id,aud,role,email,encrypted_password,email_confirmed_at,raw_app_meta_data,raw_user_meta_data,created_at,updated_at,confirmation_token,recovery_token,email_change_token_new,email_change)
  values('00000000-0000-0000-0000-000000000000',uid,'authenticated','authenticated','parent@riverdale-hub.example',extensions.crypt('CHANGE_ME',extensions.gen_salt('bf')),now(),'{"provider":"email","providers":["email"]}','{}',now(),now(),'','','','');
  insert into auth.identities(id,provider_id,user_id,identity_data,provider,last_sign_in_at,created_at,updated_at)
  values(gen_random_uuid(),uid::text,uid,jsonb_build_object('sub',uid::text,'email','parent@riverdale-hub.example','email_verified',true),'email',now(),now(),now());
  insert into public.hub_profiles(user_id,role,student_id,display_name) values(uid,'parent','s1','Rakesh Mehta (test parent)');
end $$;
