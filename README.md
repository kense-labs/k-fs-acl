# k-fs-acl

K0115 · 文件权限列表 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

访问控制列表(ACL)求值器，支持 Allow/Deny 规则与 RWX 位掩码(0..7)，严格贯彻显式 Deny 优先于 Allow。

## 架构与安装

根门面 [`fs_acl.k`](fs_acl.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import fs_acl;`：

```sh
k add kense-labs/k-fs-acl --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](fs_acl.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：枚举主体的 Allow 掩码 0..7 与 Deny 掩码 0..7 组合，校验有效权限等于 allow & (~deny) & 7 且非法主体被拒。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
