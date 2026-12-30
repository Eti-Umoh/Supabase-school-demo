-- Demo data. Run after the migration.
-- Users are created separately (Dashboard > Authentication > Users):
--   admin-a@demo.test and admin-b@demo.test (use throwaway passwords)

insert into schools (name) values
  ('Green Hill Academy'),
  ('Royal Crest College');

insert into memberships (user_id, school_id, role)
select u.id, s.id, 'admin'
from auth.users u, schools s
where u.email = 'admin-a@demo.test' and s.name = 'Green Hill Academy';

insert into memberships (user_id, school_id, role)
select u.id, s.id, 'admin'
from auth.users u, schools s
where u.email = 'admin-b@demo.test' and s.name = 'Royal Crest College';

insert into pupils (school_id, full_name, class_name)
select s.id, v.full_name, v.class_name
from schools s,
  (values ('Ada Okafor', 'JSS 1'), ('Tunde Bello', 'JSS 2'), ('Chioma Eze', 'SS 1')) as v(full_name, class_name)
where s.name = 'Green Hill Academy';

insert into pupils (school_id, full_name, class_name)
select s.id, v.full_name, v.class_name
from schools s,
  (values ('Emeka Nwosu', 'JSS 3'), ('Fatima Yusuf', 'SS 2'), ('Kemi Adeyemi', 'SS 3')) as v(full_name, class_name)
where s.name = 'Royal Crest College';
