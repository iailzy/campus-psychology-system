# 心屿系统设计说明

## 1. 设计目标

系统面向高校学生、心理咨询师和心理中心管理员，覆盖预约、咨询记录、匿名表达、风险筛查和通知提醒。

设计要求：

- 低压力、可信赖的心理支持体验。
- 预约流程清楚，避免重复时段。
- 树洞不保存发布者身份。
- 高风险测评能够进入人工跟进流程。
- 角色权限和数据边界明确。

## 2. MVC 分层

```text
Servlet Controller
  -> DAO / JDBC
  -> MySQL 8.0
  -> JSP + JSTL View
```

安全过滤器顺序：

```text
EncodingFilter
  -> SecurityHeadersFilter
  -> CsrfFilter
  -> AuthFilter
  -> NotificationFilter
```

## 3. 核心模块

| 模块 | 学生 | 咨询师 | 管理员 |
| --- | --- | --- | --- |
| 预约 | 创建、筛选、取消 | 审核、日程 | 总览 |
| 咨询记录 | 查看开放摘要 | 创建和编辑 | 不查看正文 |
| 树洞 | 匿名发布、支持 | 专业回应 | 审核 |
| 测评 | PHQ-9 / GAD-7 | 风险查看、跟进 | 风险统计 |
| 通知 | 接收 | 接收 | 接收 |
| 账号 | 注册、个人资料 | 专业资料 | 用户管理 |

## 4. 核心数据模型

```mermaid
erDiagram
    USERS ||--o| COUNSELOR_PROFILES : has
    USERS ||--o{ APPOINTMENTS : student
    USERS ||--o{ APPOINTMENTS : counselor
    APPOINTMENTS ||--o| COUNSELING_RECORDS : produces
    APPOINTMENTS ||--o| APPOINTMENT_FEEDBACK : receives
    USERS ||--o{ ASSESSMENTS : completes
    ASSESSMENTS ||--o{ ASSESSMENT_ANSWERS : contains
    TREE_HOLE_POSTS ||--o{ TREE_HOLE_REPLIES : receives
    USERS ||--o{ NOTIFICATIONS : receives
```

## 5. 关键业务规则

- 同一咨询师同一日期的有效时段不能重复预约。
- 预约创建使用数据库行锁，避免并发冲突。
- 只有所属咨询师能够审核对应预约。
- 预约完成后，学生可以提交或更新服务评价。
- PHQ-9 自伤相关条目不为零时，风险级别升级并通知咨询师和管理员。
- 高风险测评支持跟进状态：待跟进、已联系、已预约、已结案。
- 树洞内容只有审核通过后才公开。
- 修改密码或管理员重置密码后，旧 Session 自动失效。
- 数据库密码不写入公开仓库。

## 6. 安全设计

- BCrypt 密码哈希。
- CSRF Token 校验。
- 登录失败次数限制。
- 角色路径访问控制。
- Session 版本和周期复核。
- 安全响应头。
- JSTL 输出转义。
- 参数化 SQL。

## 7. 已知边界

本项目为课程设计，不构成医疗诊断系统。正式生产部署还需要 HTTPS、操作审计、数据备份、敏感字段加密、个人信息删除机制和专职运维。
