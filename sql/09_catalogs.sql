SELECT version();
SELECT current_user;
SELECT current_database();

SELECT rolname, rolcanlogin, rolsuper, rolinherit,
       rolcreaterole, rolcreatedb
FROM pg_roles
WHERE rolname IN ('group_listeners', 'group_content_managers',
    'listener_user1', 'listener_user2', 'manager_user1', 'manager_user2')
ORDER BY rolname;

SELECT g.rolname AS group_role, m.rolname AS member_role,
       am.admin_option, am.inherit_option, am.set_option
FROM pg_auth_members am
JOIN pg_roles g ON g.oid = am.roleid
JOIN pg_roles m ON m.oid = am.member
WHERE g.rolname IN ('group_listeners', 'group_content_managers')
ORDER BY group_role, member_role;

SELECT grantee, table_name,
       STRING_AGG(privilege_type, ', ' ORDER BY privilege_type) AS privileges
FROM information_schema.table_privileges
WHERE table_schema = 'public'
AND grantee IN ('group_listeners', 'group_content_managers')
GROUP BY grantee, table_name
ORDER BY grantee, table_name;

SELECT schemaname, tablename FROM pg_tables
WHERE schemaname = 'public' ORDER BY tablename;

SELECT table_name, column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'public' AND is_nullable = 'NO'
ORDER BY table_name, ordinal_position;

SELECT t.relname AS table_name, c.conname AS constraint_name,
       CASE c.contype
           WHEN 'p' THEN 'PRIMARY KEY' WHEN 'f' THEN 'FOREIGN KEY'
           WHEN 'u' THEN 'UNIQUE' WHEN 'c' THEN 'CHECK'
           WHEN 'x' THEN 'EXCLUSION'
       END AS constraint_type,
       pg_get_constraintdef(c.oid) AS definition
FROM pg_constraint c
JOIN pg_class t ON t.oid = c.conrelid
JOIN pg_namespace n ON n.oid = t.relnamespace
WHERE n.nspname = 'public'
AND c.contype IN ('p', 'f', 'u', 'c', 'x')
ORDER BY table_name, constraint_type;
