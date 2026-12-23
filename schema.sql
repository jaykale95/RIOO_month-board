create table clients(id uuid primary key default gen_random_uuid(), name text not null, share_token uuid not null default gen_random_uuid());
create table posts(
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references clients(id),
  title text not null,
  type text not null check (type in ('Reel','Static')),
  owner text not null,
  due date not null,
  go_live date not null,
  status text not null default 'Idea' check (status in ('Idea','Script','Shoot','Edit','Client review','Approved','Live'))
);
alter table clients enable row level security;
alter table posts enable row level security;
create policy team_clients on clients for all to authenticated using (true) with check (true);
create policy team_posts on posts for all to authenticated using (true) with check (true);

-- Read-only client link: returns safe columns only, and only for a valid token
create function client_view(token uuid)
returns table(client text, title text, type text, status text, go_live date)
language sql security definer set search_path = public as $$
  select c.name, p.title, p.type, p.status, p.go_live
  from posts p join clients c on c.id = p.client_id
  where c.share_token = token
    and date_trunc('month', p.go_live) = date_trunc('month', now() at time zone 'Asia/Kolkata')
  order by p.go_live
$$;
grant execute on function client_view(uuid) to anon;

-- Sample month: 4 reels, 4 statics
with c as (insert into clients(name) values ('Demo Client') returning id)
insert into posts(client_id,title,type,owner,due,go_live,status)
select c.id, v.t, v.y, v.o, current_date+v.d, current_date+v.d+2, v.s from c, (values
 ('Founder story','Reel','Asha',-6,'Live'),
 ('Offer announcement','Static','Ravi',-2,'Client review'),
 ('Behind the scenes','Reel','Meera',-1,'Edit'),
 ('Product tips','Static','Ravi',1,'Script'),
 ('Customer review','Reel','Asha',3,'Shoot'),
 ('Festive greeting','Static','Meera',0,'Approved'),
 ('How it is made','Reel','Meera',6,'Idea'),
 ('Month recap','Static','Asha',7,'Idea')
) v(t,y,o,d,s);
