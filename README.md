# 「玩租通」玩具租赁全流程管理系统

一个用 **Python Flask + MySQL** 实现的玩具租赁门店管理系统，覆盖进货、入会、出租、归还、盘点、交接班全流程。

数据库原理及应用课程设计（金科2401 · 20240058042 · 2026 年 11 月），个人独立完成：从需求分析、E-R 建模、六表落地、索引与视图、存储过程与事务，到 Flask 前后端联通与运行验证。

![首页](04_图示/fig13_index.png)

## 功能模块

| 模块 | 页面 | 做了什么 |
|---|---|---|
| 首页 | `/` | 统计玩具总数、在库数量、当前在借、会员人数，并列出在借明细 |
| 玩具管理 | `/toys` | 玩具进货录入（新增）、按状态筛选玩具列表（查询） |
| 会员管理 | `/members` | 会员入会（赠送 10 点）、会员列表查询 |
| 办理出租 | `/rent` | 选会员、选在库玩具、选营业员，调用存储过程 `sp_rent_toy` |
| 办理归还 | `/return` | 列出在借记录，填损坏费后调用 `sp_return_toy` |
| 玩具盘点 | `/check` | 登记盘点结果，按结果更新玩具状态（在库/维修/报废） |
| 交接班 | `/shift` | 按班次时间段统计出租、归还笔数与损坏费，写入交接班表 |

## 数据库设计

| 项目 | 内容 |
|---|---|
| 表 | 6 张：`member`、`toy`、`employee`、`rental`、`inventory_check`、`shift` |
| 外键 | 6 条，集中在 `rental`、`inventory_check`、`shift`，字段全部 `NOT NULL` |
| 索引 | `idx_toy_status`、`idx_rental_rent_date`、`idx_member_name`，另有 `phone` 唯一约束 |
| 视图 | 2 个：`v_toy_status`、`v_current_rental` |
| 存储过程 | 2 个：`sp_rent_toy`、`sp_return_toy`，内含事务、`FOR UPDATE` 行锁与失败回滚 |
| 演示数据 | 会员 4 人、玩具 5 个、营业员 2 人 |

字段级清单、外键约束、索引选择性、事务与并发场景的详细说明见 [`02_数据库设计说明.md`](02_数据库设计说明.md)。

![E-R 图](04_图示/er_new.png)
![关系模式](04_图示/schema.png)

## 页面截图

| 玩具管理 | 会员管理 |
|---|---|
| ![玩具](04_图示/fig14_toys.png) | ![会员](04_图示/fig15_members.png) |

| 办理出租 | 办理归还 |
|---|---|
| ![出租](04_图示/fig16_rent.png) | ![归还](04_图示/fig17_return.png) |

## 技术栈

- 后端：Python 3 / Flask 3
- 数据库：MySQL 8（InnoDB，utf8mb4）
- 驱动：PyMySQL + `DictCursor`
- 前端：Jinja2 模板 + 原生 HTML/CSS，无第三方前端框架

## 目录结构

```
.
├── 01_项目复盘报告.docx               # 全过程复盘：需求、概念/逻辑/物理/行为设计、落地、验证、改进
├── 02_数据库设计说明.md               # 六表字段级清单、外键、索引、视图、存储过程、事务
├── 03_源码/
│   ├── app.py                        # 全部路由与数据库操作
│   ├── config.py                     # 连接参数（读环境变量，可被 config_local.py 覆盖）
│   ├── requirements.txt
│   ├── toy_rental.sql                # 建表、外键、索引、视图、存储过程、演示数据
│   ├── 运行说明.txt
│   └── templates/                    # base.html + 7 个功能页面
├── 04_图示/                          # E-R 图、关系模式图、运行截图
└── 玩具租赁全流程管理系统_项目复盘.pptx  # 汇报幻灯片，10 页
```

## 快速开始

**1. 装依赖**

```bash
pip install -r 03_源码/requirements.txt
```

**2. 建库并导入表结构**

```sql
CREATE DATABASE toy_rental DEFAULT CHARACTER SET utf8mb4;
```

```bash
mysql -u root -p toy_rental < 03_源码/toy_rental.sql
```

**3. 配置本机数据库密码**

复制 `03_源码/config_local.py.example` 为 `03_源码/config_local.py`，填入你自己的 MySQL 账号密码。该文件已被 `.gitignore` 排除，不会上传；也可以用环境变量 `TOY_DB_HOST` / `TOY_DB_PORT` / `TOY_DB_USER` / `TOY_DB_PASSWORD` / `TOY_DB_NAME` 覆盖。

**4. 启动**

```bash
cd 03_源码
python app.py
```

浏览器打开 `http://127.0.0.1:5000`。

**5. 演示路径**

玩具列表看状态 → 出租页选会员与在库玩具 → 提交后看点数与状态变化 → 归还页填损坏费 → 回首页看当前在借与当班统计。

## 常见问题

| 报错 | 原因 |
|---|---|
| 1045 | 数据库密码不对，改 `config_local.py` |
| 1049 | 库名不对，检查是否为 `toy_rental` |
| 1146 | 表没建，先执行 `toy_rental.sql` |
| 页面打不开 | 端口被占用，把 `app.py` 末尾的 5000 改成 5001 |

## 已知不足（如实记录）

1. 无登录与角色权限，营业员与管理员共用同一套页面。
2. 合法性主要靠存储过程校验，绕过程序直改库仍可写入不合规数据；触发器未做。
3. 交接班按时间段匹配班次，未开班或跨班操作会漏计。
4. 测试数据量小，索引收益未在大数据量下验证。

## 后续计划

- 增加登录与角色权限（管理员 / 营业员）
- 补充触发器做库内兜底校验
- 部署为公网可访问的在线演示
