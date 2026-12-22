-- 在现有项目数据库中执行。匹配原版样例后再清理，保留现有密码、系统权限和业务记录。
SET NAMES utf8mb4;
START TRANSACTION;

SET @duojia_admin = (
  SELECT u.user_id
  FROM sys_user u
  WHERE u.user_id = 1 AND u.user_name IN ('admin', 'huyulong') AND u.del_flag = '0'
    AND NOT EXISTS (
      SELECT 1 FROM sys_user conflict_user
      WHERE conflict_user.user_id <> u.user_id AND conflict_user.del_flag = '0'
        AND (conflict_user.user_name = 'huyulong' OR conflict_user.phonenumber = '15536632432')
    )
);
SET @duojia_company = (
  SELECT dept_id FROM sys_dept
  WHERE dept_id = 100 AND parent_id = 0 AND del_flag = '0'
    AND dept_name IN ('若依科技', '山西铎迦科技')
);
SET @duojia_ready = @duojia_admin IS NOT NULL AND @duojia_company IS NOT NULL;

-- 原版管理员归到公司根节点，已有自定义部门、昵称和邮箱则保留。
SET @duojia_admin_from_demo_dept = EXISTS (
  SELECT 1 FROM sys_user u JOIN sys_dept d ON d.dept_id = u.dept_id
  WHERE u.user_id = @duojia_admin AND d.dept_id = 103 AND d.parent_id = 101
    AND d.dept_name = '研发部门' AND d.leader = '若依' AND d.email = 'ry@qq.com'
    AND d.create_by = 'admin' AND d.update_time IS NULL
);
UPDATE sys_user
SET user_name = 'huyulong',
    phonenumber = '15536632432',
    nick_name = IF(nick_name = '若依', '山西铎迦科技', nick_name),
    email = IF(email = 'ry@163.com', '', email),
    dept_id = IF(@duojia_admin_from_demo_dept, @duojia_company, dept_id),
    update_by = 'huyulong', update_time = CURRENT_TIMESTAMP
WHERE @duojia_ready AND user_id = @duojia_admin
  AND (user_name <> 'huyulong' OR phonenumber <> '15536632432' OR phonenumber IS NULL
       OR nick_name = '若依' OR email = 'ry@163.com' OR @duojia_admin_from_demo_dept);

UPDATE sys_dept
SET dept_name = '山西铎迦科技',
    leader = IF(leader = '若依', NULL, leader),
    phone = IF(phone = '15888888888', NULL, phone),
    email = IF(email = 'ry@qq.com', NULL, email),
    update_by = 'huyulong', update_time = CURRENT_TIMESTAMP
WHERE @duojia_ready AND dept_id = @duojia_company
  AND (dept_name = '若依科技' OR leader = '若依' OR phone = '15888888888' OR email = 'ry@qq.com');

-- 仅删除仍具有原版账号资料、密码指纹和授权关系的测试员。
SET @duojia_demo_user = (
  SELECT u.user_id FROM sys_user u
  WHERE @duojia_ready AND u.user_id = 2 AND u.dept_id = 105 AND u.user_name = 'ry'
    AND u.nick_name = '若依' AND u.user_type = '00' AND u.email = 'ry@qq.com'
    AND u.phonenumber = '15666666666' AND u.sex = '1' AND u.avatar = ''
    AND SHA2(u.password, 256) = '7e2b630aacbff3e74c2008a8975ef784f36740dc9e85060feb9c515aa298fad6'
    AND u.status = '0' AND u.del_flag = '0' AND u.login_ip = '127.0.0.1'
    AND u.login_date = u.create_time AND u.pwd_update_date = u.create_time
    AND u.create_by = 'admin' AND u.update_by = '' AND u.update_time IS NULL AND u.remark = '测试员'
    AND NOT EXISTS (SELECT 1 FROM sys_user_role r WHERE r.user_id = u.user_id AND r.role_id <> 2)
    AND NOT EXISTS (SELECT 1 FROM sys_user_post p WHERE p.user_id = u.user_id AND p.post_id <> 2)
);
DELETE FROM sys_notice_read WHERE user_id = @duojia_demo_user;
DELETE FROM sys_user_role WHERE user_id = @duojia_demo_user;
DELETE FROM sys_user_post WHERE user_id = @duojia_demo_user;
DELETE FROM sys_user WHERE user_id = @duojia_demo_user;

-- 删除无人使用且权限和数据范围均维持原版配置的样例角色。
SET @duojia_demo_role = (
  SELECT r.role_id FROM sys_role r
  WHERE @duojia_ready AND r.role_id = 2 AND r.role_name = '普通角色' AND r.role_key = 'common'
    AND r.role_sort = 2 AND r.data_scope = '2' AND r.menu_check_strictly = 1 AND r.dept_check_strictly = 1
    AND r.status = '0' AND r.del_flag = '0' AND r.create_by = 'admin' AND r.update_by = ''
    AND r.update_time IS NULL AND r.remark = '普通角色'
    AND NOT EXISTS (SELECT 1 FROM sys_user_role u WHERE u.role_id = r.role_id)
    AND (SELECT COUNT(*) FROM sys_role_dept d WHERE d.role_id = r.role_id) = 3
    AND NOT EXISTS (SELECT 1 FROM sys_role_dept d WHERE d.role_id = r.role_id AND d.dept_id NOT IN (100, 101, 105))
    AND (SELECT COUNT(*) FROM sys_role_menu m WHERE m.role_id = r.role_id) = 85
    AND NOT EXISTS (
      SELECT 1 FROM sys_role_menu m WHERE m.role_id = r.role_id
        AND m.menu_id NOT BETWEEN 1 AND 4 AND m.menu_id NOT BETWEEN 100 AND 117
        AND m.menu_id NOT BETWEEN 500 AND 501 AND m.menu_id NOT BETWEEN 1000 AND 1060
    )
);
DELETE FROM sys_role_dept WHERE role_id = @duojia_demo_role;
DELETE FROM sys_role_menu WHERE role_id = @duojia_demo_role;
DELETE FROM sys_role WHERE role_id = @duojia_demo_role;

DELETE assigned_post FROM sys_user_post assigned_post
JOIN sys_post p ON p.post_id = assigned_post.post_id
WHERE @duojia_ready AND @duojia_admin_from_demo_dept AND assigned_post.user_id = @duojia_admin
  AND (p.post_id, p.post_code, p.post_name, p.post_sort) = (1, 'ceo', '董事长', 1)
  AND p.status = '0' AND p.create_by = 'admin' AND p.update_by = '' AND p.update_time IS NULL AND p.remark = '';

DELETE p FROM sys_post p
LEFT JOIN sys_user_post u ON u.post_id = p.post_id
WHERE @duojia_ready AND u.user_id IS NULL
  AND p.status = '0' AND p.create_by = 'admin' AND p.update_by = '' AND p.update_time IS NULL AND p.remark = ''
  AND (p.post_id, p.post_code, p.post_name, p.post_sort) IN (
    (1, 'ceo', '董事长', 1), (2, 'se', '项目经理', 2), (3, 'hr', '人力资源', 3), (4, 'user', '普通员工', 4)
  );

-- 先清理未被用户、角色或实际子部门引用的样例部门，再检查样例分公司。
DELETE d FROM sys_dept d
LEFT JOIN sys_user u ON u.dept_id = d.dept_id
LEFT JOIN sys_role_dept r ON r.dept_id = d.dept_id
LEFT JOIN sys_dept child ON child.parent_id = d.dept_id
WHERE @duojia_ready AND u.user_id IS NULL AND r.role_id IS NULL AND child.dept_id IS NULL
  AND d.status = '0' AND d.del_flag = '0' AND d.leader = '若依' AND d.phone = '15888888888' AND d.email = 'ry@qq.com'
  AND d.create_by = 'admin' AND d.update_by = '' AND d.update_time IS NULL
  AND (d.dept_id, d.parent_id, d.ancestors, d.dept_name, d.order_num) IN (
    (103, 101, '0,100,101', '研发部门', 1), (104, 101, '0,100,101', '市场部门', 2),
    (105, 101, '0,100,101', '测试部门', 3), (106, 101, '0,100,101', '财务部门', 4),
    (107, 101, '0,100,101', '运维部门', 5), (108, 102, '0,100,102', '市场部门', 1),
    (109, 102, '0,100,102', '财务部门', 2)
  );

DELETE d FROM sys_dept d
LEFT JOIN sys_user u ON u.dept_id = d.dept_id
LEFT JOIN sys_role_dept r ON r.dept_id = d.dept_id
LEFT JOIN sys_dept child ON child.parent_id = d.dept_id
WHERE @duojia_ready AND u.user_id IS NULL AND r.role_id IS NULL AND child.dept_id IS NULL
  AND d.status = '0' AND d.del_flag = '0' AND d.leader = '若依' AND d.phone = '15888888888' AND d.email = 'ry@qq.com'
  AND d.create_by = 'admin' AND d.update_by = '' AND d.update_time IS NULL
  AND (d.dept_id, d.parent_id, d.ancestors, d.dept_name, d.order_num) IN (
    (101, 100, '0,100', '深圳总公司', 1), (102, 100, '0,100', '长沙分公司', 2)
  );

SET @duojia_demo_menu = (
  SELECT m.menu_id FROM sys_menu m
  WHERE @duojia_ready AND m.menu_id = 4 AND m.parent_id = 0 AND m.order_num = 4 AND m.menu_name = '若依官网'
    AND m.path = 'http://ruoyi.vip' AND m.component IS NULL AND m.query = '' AND m.route_name = ''
    AND m.is_frame = 0 AND m.is_cache = 0 AND m.menu_type = 'M' AND m.visible = '0' AND m.status = '0'
    AND m.perms = '' AND m.icon = 'guide' AND m.remark = '若依官网地址'
    AND m.create_by = 'admin' AND m.update_by = '' AND m.update_time IS NULL
    AND NOT EXISTS (SELECT 1 FROM sys_menu child WHERE child.parent_id = m.menu_id)
);
DELETE FROM sys_role_menu WHERE menu_id = @duojia_demo_menu;
DELETE FROM sys_menu WHERE menu_id = @duojia_demo_menu;

DELETE FROM sys_job
WHERE @duojia_ready AND job_group = 'DEFAULT' AND status = '1' AND misfire_policy = '3' AND concurrent = '1'
  AND create_by = 'admin' AND update_by = '' AND update_time IS NULL AND remark = ''
  AND (job_id, job_name, invoke_target, cron_expression) IN (
    (1, '系统默认（无参）', 'ryTask.ryNoParams', '0/10 * * * * ?'),
    (2, '系统默认（有参）', 'ryTask.ryParams(''ry'')', '0/15 * * * * ?'),
    (3, '系统默认（多参）', 'ryTask.ryMultipleParams(''ry'', true, 2000L, 316.50D, 100)', '0/20 * * * * ?')
  );

-- 同时清理被删除样例公告的已读记录，按标题和正文指纹匹配。
DELETE n, r FROM sys_notice n
LEFT JOIN sys_notice_read r ON r.notice_id = n.notice_id
WHERE @duojia_ready AND n.status = '0' AND n.create_by = 'admin' AND n.update_by = ''
  AND n.update_time IS NULL AND n.remark = '管理员'
  AND (n.notice_id, n.notice_title, n.notice_type, SHA2(n.notice_content, 256)) IN (
    (1, '温馨提醒：2018-07-01 若依新版本发布啦', '2', 'd7926bb649a6990827851a4a00bc357a00d0c8193653201bd0ea7da727fd68ad'),
    (2, '维护通知：2018-07-01 若依系统凌晨维护', '1', '38ad954910e8577588c9aa3f06273cc3ffb2b220dbb46b3c4d09b903c057928b'),
    (3, '若依开源框架介绍', '1', '3e053496e4e43cdba4332b30928d6a1907ad8522bdf3d33911c9980b4d2eec46')
  );

COMMIT;

SELECT CASE WHEN @duojia_ready THEN '已完成'
            ELSE '未修改：管理员或根部门未匹配，或目标账号/手机号已被占用'
       END AS migration_result;
