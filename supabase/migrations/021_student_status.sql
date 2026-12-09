-- สถานะนักเรียน (พักการเรียน / ย้าย-ออก) แยกเป็นตารางของตัวเอง ไม่แตะตาราง students ที่ใช้ร่วมกับระบบ exam
-- ไม่มีแถว = เรียนปกติ · นักเรียนที่มีแถวจะถูกซ่อนจากรายชื่อเช็คชื่อ/คะแนน/ร้อยละ แต่ข้อมูลเดิมยังอยู่ครบ
create table if not exists public.student_status (
  id bigint generated always as identity primary key,
  student_id uuid not null unique references public.students(id) on delete cascade,
  status text not null check (status in ('suspended','left')),
  since date not null default current_date,
  reason text,
  created_by uuid default auth.uid(),
  created_at timestamptz not null default now()
);
alter table public.student_status enable row level security;
create policy student_status_select on public.student_status for select using (auth.role() = 'authenticated');
create policy student_status_write on public.student_status for all
  using (is_admin() = true or has_menu_permission('students'::text))
  with check (is_admin() = true or has_menu_permission('students'::text));
