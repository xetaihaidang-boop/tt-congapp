-- Cổng ứng dụng T&T: bảng danh sách app dùng chung
-- Chạy trong Supabase > SQL Editor của project "xetaihaidang-boop's Project".
-- Chỉ email trong bảng cong_admins mới đăng nhập XEM, THÊM, SỬA, XÓA được.

create table public.cong_admins(email text primary key);
alter table public.cong_admins enable row level security;
create policy "admin sees own row" on public.cong_admins
  for select to authenticated using (lower(email) = lower(auth.jwt()->>'email'));
insert into public.cong_admins(email) values ('xetaihaidang@gmail.com');

create or replace function public.cong_is_admin() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists(select 1 from public.cong_admins a
                where lower(a.email) = lower(coalesce(auth.jwt()->>'email','')));
$$;
revoke all on function public.cong_is_admin() from public;
grant execute on function public.cong_is_admin() to authenticated;

create table public.cong_apps(
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 40),
  url text not null check (url ~* '^https?://'),
  descr text check (char_length(descr) <= 80),
  grp text not null default 'dh' check (grp in ('dh','tc','ht','cn','cl')),
  icon text,
  sort int not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.cong_apps enable row level security;
create policy "admin reads" on public.cong_apps for select to authenticated using (public.cong_is_admin());
create policy "admin inserts" on public.cong_apps for insert to authenticated with check (public.cong_is_admin());
create policy "admin updates" on public.cong_apps for update to authenticated using (public.cong_is_admin()) with check (public.cong_is_admin());
create policy "admin deletes" on public.cong_apps for delete to authenticated using (public.cong_is_admin());

insert into public.cong_apps(name,url,descr,grp,icon,sort) values
('ERP Văn phòng','https://tt-vanphong.tiepvantt.com','Hàng lẻ · xe tải · phê duyệt','dh','office',1),
('Xe Container','https://xecont.tiepvantt.com','Quản lý xe container','dh','cont',2),
('Điều hành','https://xecont.tiepvantt.com/dieuhanh','Điều xe trên điện thoại','dh','disp',3),
('Lái xe','https://xecont.tiepvantt.com/laixe','Chuyến, chi phí của lái xe','dh','driver',4),
('OPS hiện trường','https://xecont.tiepvantt.com/ops','Nhập chi phí hiện trường','dh','ops',5),
('Đường cấm','https://duongcam.tiepvantt.com','Bản đồ đường cấm, dẫn đường','dh','ban',6),
('Hóa đơn vào','https://hoadon.tiepvantt.com','Hóa đơn mua vào, dầu theo xe','tc','invoice',7),
('Văn phòng AI','https://haiphonglogistics.tiepvantt.com/van-phong','Tổng quan số liệu','tc','ai',8),
('Meshdock','https://admin.tiepvantt.com','Quản trị máy chủ','ht','server',9),
('Website mới','https://haiphonglogistics.tiepvantt.com','haiphonglogistics','ht','globe',10),
('Website cũ','https://www.tiepvantt.com','tiepvantt.com','ht','web',11),
('Trợ lý đầu tư','https://taichinhdautu-vn.github.io','BĐS · chứng khoán · vàng','cn','chart',12),
('Báo giá nhanh','https://claude.ai/artifact/9M1ggsRCoLZS6rs25tRfNL','Tra cứu báo giá','cl','quote',13),
('Tách tuyến','https://claude.ai/artifact/X39QMuywdvyLmB5Kew7JTr','Tách điểm đi/đến','cl','route',14),
('Đường cấm (thử)','https://claude.ai/artifact/HFhJ7uGa6ioBXZJ2bVPLz5','Bản thử trên Claude','cl','map',15);

-- Kho tài khoản (kho/): chỉ lưu dữ liệu đã mã hóa trên trình duyệt
create table public.kho_meta(
  owner uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  salt text not null, iter int not null, chk_iv text not null, chk_ct text not null,
  created_at timestamptz not null default now()
);
create table public.kho_items(
  id uuid primary key default gen_random_uuid(),
  owner uuid not null default auth.uid() references auth.users(id) on delete cascade,
  iv text not null check (char_length(iv) < 100),
  ct text not null check (char_length(ct) < 20000),
  updated_at timestamptz not null default now()
);
create index kho_items_owner_idx on public.kho_items(owner);
alter table public.kho_meta enable row level security;
alter table public.kho_items enable row level security;
create policy "kho meta owner" on public.kho_meta for all to authenticated
  using (owner = (select auth.uid()) and public.cong_is_admin()) with check (owner = (select auth.uid()) and public.cong_is_admin());
create policy "kho items owner" on public.kho_items for all to authenticated
  using (owner = (select auth.uid()) and public.cong_is_admin()) with check (owner = (select auth.uid()) and public.cong_is_admin());
revoke all on public.kho_meta, public.kho_items from anon;
grant select, insert, update, delete on public.kho_meta, public.kho_items to authenticated;
