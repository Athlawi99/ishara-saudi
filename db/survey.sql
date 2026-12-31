create table if not exists public.ishara_survey (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  consent boolean not null,
  hearing text check (hearing in ('أصم','ضعيف سمع')),
  gender text check (gender in ('ذكر','أنثى')),
  age text check (age in ('أقل من 18','18–25','26–35','أكثر من 35')),
  sign_level text check (sign_level in ('ممتازة','متوسطة','ضعيفة')),
  reading text check (reading in ('ممتازة','متوسطة','ضعيفة')),
  q1 smallint check (q1 between 1 and 3), q2 smallint check (q2 between 1 and 3), q3 smallint check (q3 between 1 and 3),
  q4 smallint check (q4 between 1 and 3), q5 smallint check (q5 between 1 and 3), q6 smallint check (q6 between 1 and 3),
  q7 smallint check (q7 between 1 and 3), q8 smallint check (q8 between 1 and 3), q9 smallint check (q9 between 1 and 3),
  q10 smallint check (q10 between 1 and 3), q11 smallint check (q11 between 1 and 3), q12 smallint check (q12 between 1 and 3),
  device_id text, user_agent text, ip_hash text
);
create or replace function public.ishara_survey_stamp() returns trigger language plpgsql security definer set search_path=public,extensions as $$
declare h json; ip text;
begin
  h := coalesce(current_setting('request.headers', true),'{}')::json;
  ip := split_part(coalesce(h->>'x-forwarded-for', h->>'cf-connecting-ip',''),',',1);
  new.created_at := now();
  new.user_agent := left(h->>'user-agent',300);
  new.ip_hash := left(encode(extensions.digest(ip||':ishara-2027','sha256'),'hex'),16);
  return new;
end $$;
drop trigger if exists ishara_survey_stamp on public.ishara_survey;
create trigger ishara_survey_stamp before insert on public.ishara_survey for each row execute function public.ishara_survey_stamp();
alter table public.ishara_survey enable row level security;
revoke all on public.ishara_survey from anon, authenticated;
grant insert (consent,hearing,gender,age,sign_level,reading,q1,q2,q3,q4,q5,q6,q7,q8,q9,q10,q11,q12,device_id) on public.ishara_survey to anon, authenticated;
grant select on public.ishara_survey to authenticated;
drop policy if exists "anyone can answer" on public.ishara_survey;
create policy "anyone can answer" on public.ishara_survey for insert to anon, authenticated with check (true);
drop policy if exists "admin read survey" on public.ishara_survey;
create policy "admin read survey" on public.ishara_survey for select to authenticated using (auth.jwt()->>'email'='ebnkadoon@gmail.com');

create or replace view public."استبانة_إشارة" with (security_invoker=true) as
select id as "م",
  to_char(created_at at time zone 'Asia/Riyadh','YYYY-MM-DD HH24:MI') as "الوقت",
  case when consent then 'نعم' else 'لا' end as "الموافقة",
  hearing as "حالة السمع", gender as "الجنس", age as "العمر", sign_level as "لغة الإشارة", reading as "قراءة العربية",
  q1 as "ع1",q2 as "ع2",q3 as "ع3",q4 as "ع4",q5 as "ع5",q6 as "ع6",q7 as "ع7",q8 as "ع8",q9 as "ع9",q10 as "ع10",q11 as "ع11",q12 as "ع12",
  round((q1+q2+q3)/3.0,2) as "وضوح الإشارات",
  round((q4+q5+q6)/3.0,2) as "فهم الكلام",
  round((q7+q8+q9)/3.0,2) as "سهولة الاستخدام",
  round((q10+q11+q12)/3.0,2) as "الفائدة والرضا",
  round((q1+q2+q3+q4+q5+q6+q7+q8+q9+q10+q11+q12)/12.0,2) as "المتوسط العام",
  device_id as "رقم الجهاز", ip_hash as "بصمة الشبكة", user_agent as "المتصفح"
from public.ishara_survey order by id;
grant select on public."استبانة_إشارة" to authenticated;
