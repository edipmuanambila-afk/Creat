-- CREAT: políticas de acesso administrativo
-- Execute este SQL DEPOIS de criar a conta do administrador em Supabase > Authentication > Users.
-- Substitua o email abaixo pelo email exacto usado nessa conta.

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

alter table public.admin_users enable row level security;
grant select on public.admin_users to authenticated;

drop policy if exists "Admin pode ver a sua própria autorização" on public.admin_users;
create policy "Admin pode ver a sua própria autorização"
on public.admin_users for select to authenticated
using (user_id = auth.uid());

-- Regista a conta de administrador autorizada (ajuste o email se necessário).
insert into public.admin_users (user_id)
select id from auth.users where email = 'edipmuanambila@gmail.com'
on conflict (user_id) do nothing;

-- Só utilizadores registados na lista admin_users podem consultar e alterar pedidos.
drop policy if exists "Administradores podem consultar pedidos" on public.pedidos;
create policy "Administradores podem consultar pedidos"
on public.pedidos for select to authenticated
using (exists (select 1 from public.admin_users a where a.user_id = auth.uid()));

drop policy if exists "Administradores podem atualizar pedidos" on public.pedidos;
create policy "Administradores podem atualizar pedidos"
on public.pedidos for update to authenticated
using (exists (select 1 from public.admin_users a where a.user_id = auth.uid()))
with check (exists (select 1 from public.admin_users a where a.user_id = auth.uid()));
