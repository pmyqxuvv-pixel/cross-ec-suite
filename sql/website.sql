-- 选中项目数据库后运行。已有官网草稿和已发布内容会保留。
SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS website_content (
  id TINYINT NOT NULL,
  draft_json JSON NOT NULL,
  published_json JSON NULL,
  revision BIGINT NOT NULL,
  updated_by VARCHAR(64) NOT NULL DEFAULT '',
  updated_time DATETIME NOT NULL,
  published_time DATETIME NULL,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='公司官网内容';

START TRANSACTION;

SET @website_seed = '{
  "siteName": "山西铎迦科技",
  "tagline": "跨境电商与渠道运营",
  "seoTitle": "山西铎迦科技 | 跨境电商",
  "seoDescription": "了解山西铎迦科技的跨境电商业务、渠道运营方向、仓配与履约协同。",
  "logo": "",
  "hero": [
    {
      "title": "让商品走向更多市场",
      "subtitle": "山西铎迦科技聚焦跨境电商，关注从商品准备、渠道运营到海外交付的各个环节。",
      "image": "/website-media/hero-logistics.jpg"
    },
    {
      "title": "从仓储到交付",
      "subtitle": "围绕库存、拣配、发货与运输衔接，了解商品从仓库抵达跨境消费者的全过程。",
      "image": "/website-media/warehouse.jpg"
    },
    {
      "title": "连接商品与海外消费者",
      "subtitle": "了解目标市场与销售渠道，根据商品特点选择合适的跨境经营方式。",
      "image": "/website-media/commerce.jpg"
    }
  ],
  "about": {
    "title": "关于山西铎迦科技",
    "description": "山西铎迦科技是一家关注跨境电商的公司。我们的业务围绕商品、渠道和履约展开，从理解海外消费者需求出发，关注商品在跨境流转过程中的实际问题。",
    "image": "/website-media/about.jpg"
  },
  "services": [
    {
      "title": "跨境电商运营",
      "summary": "了解商品、消费者和目标市场。",
      "description": "围绕商品特点、市场需求和销售场景，梳理选品、商品信息准备及跨境销售所需环节。",
      "image": "/website-media/commerce.jpg"
    },
    {
      "title": "店铺与渠道",
      "summary": "将商品带到合适的销售渠道。",
      "description": "关注渠道定位、商品展示和日常经营，帮助团队理解不同销售渠道的特点与运营节奏。",
      "image": "/website-media/about.jpg"
    },
    {
      "title": "仓储与履约",
      "summary": "梳理从库存到交付的业务流程。",
      "description": "关注库存准备、出库、运输及交付节点，结合商品和目的地要求讨论合适的履约方式。",
      "image": "/website-media/warehouse.jpg"
    }
  ],
  "faqs": [
    {
      "question": "官网可以了解哪些内容？",
      "answer": "您可以了解山西铎迦科技的业务方向，以及跨境电商运营、渠道和履约相关介绍。"
    },
    {
      "question": "沟通合作前可以准备哪些信息？",
      "answer": "建议准备商品品类、目标市场、当前销售渠道，以及希望优先讨论的问题。"
    }
  ],
  "contact": {
    "phone": "",
    "email": "",
    "address": "",
    "wechat": "",
    "qrImage": ""
  },
  "footerText": "山西铎迦科技"
}';

-- 已存在时锁住该行直到事务结束，以串行化重复安装的菜单写入。
INSERT INTO website_content (id, draft_json, published_json, revision, updated_by, updated_time, published_time)
VALUES (1, @website_seed, @website_seed, 1, 'system', NOW(), NOW())
ON DUPLICATE KEY UPDATE id = 1;

SET @website_root_id = (
  SELECT menu_id FROM sys_menu
  WHERE parent_id = 0 AND path IN ('website', '/website') AND menu_type = 'M'
    AND (route_name = 'WebsiteAdmin' OR menu_name = '官网管理')
  ORDER BY menu_id LIMIT 1
);
INSERT INTO sys_menu
  (menu_name, parent_id, order_num, path, route_name, is_frame, is_cache, menu_type, visible, status,
   icon, create_by, create_time, remark)
SELECT '官网管理', 0, 4, 'website', 'WebsiteAdmin', 1, 0, 'M', '0', '0', 'guide', 'system', NOW(), '公司官网管理'
WHERE @website_root_id IS NULL
  AND NOT EXISTS (SELECT 1 FROM sys_menu WHERE parent_id = 0 AND path IN ('website', '/website'));
SET @website_root_id = (
  SELECT menu_id FROM sys_menu
  WHERE parent_id = 0 AND path IN ('website', '/website') AND menu_type = 'M'
    AND (route_name = 'WebsiteAdmin' OR menu_name = '官网管理')
  ORDER BY menu_id LIMIT 1
);

INSERT INTO sys_menu
  (menu_name, parent_id, order_num, path, component, route_name, is_frame, is_cache, menu_type,
   visible, status, perms, icon, create_by, create_time, remark)
SELECT '内容管理', @website_root_id, 1, 'content', 'website/content/index', 'WebsiteContent', 1, 1,
       'C', '0', '0', 'website:content:query', 'edit', 'system', NOW(), '维护并发布官网内容'
WHERE @website_root_id IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM sys_menu WHERE parent_id = @website_root_id AND path IN ('content', '/content')
  );
SET @website_content_menu_id = (
  SELECT menu_id FROM sys_menu
  WHERE parent_id = @website_root_id AND path IN ('content', '/content') AND menu_type = 'C'
    AND component = 'website/content/index' AND perms = 'website:content:query'
  ORDER BY menu_id LIMIT 1
);

INSERT INTO sys_menu
  (menu_name, parent_id, order_num, path, is_frame, is_cache, menu_type, visible, status, perms,
   icon, create_by, create_time, remark)
SELECT p.menu_name, @website_content_menu_id, p.order_num, '', 1, 0, 'F', '0', '0', p.perms,
       '#', 'system', NOW(), ''
FROM (
  SELECT '保存官网草稿' AS menu_name, 1 AS order_num, 'website:content:edit' AS perms
  UNION ALL
  SELECT '发布官网内容', 2, 'website:content:publish'
) p
WHERE @website_content_menu_id IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM sys_menu m
    WHERE m.parent_id = @website_content_menu_id AND m.menu_type = 'F' AND m.perms = p.perms
  );

COMMIT;
