# Foundry ERC20 测试指南

为MyToken (ERC20) 合约生成了三种类型的Foundry测试脚本：

## 📁 文件结构

```
test/
├── MyToken.t.sol           # 普通单元测试
├── MyTokenFuzz.t.sol       # 模糊测试
└── MyTokenInvariant.t.sol  # 不变量测试
```

## 🧪 测试类型说明

### 1. 普通测试脚本 (MyToken.t.sol)
**目的**: 测试ERC20合约的核心功能

**包含测试**:
- ✅ 初始部署测试 (名称、符号、小数位、初始供应量)
- ✅ 转账测试 (成功、失败、边界条件)
- ✅ 批准和代理转账测试
- ✅ 增加/减少授权测试
- ✅ 多次转账和边界条件测试

**运行命令**:
```bash
forge test --match-contract MyTokenTest -v
```

### 2. 模糊测试脚本 (MyTokenFuzz.t.sol)
**目的**: 通过生成随机输入来发现边界情况和潜在的安全漏洞

**包含测试**:
- 🔀 随机转账测试
- 🔀 总供应量恒定性验证
- 🔀 批准功能模糊测试
- 🔀 授权边界测试
- 🔀 余额一致性验证
- 🔀 溢出保护测试
- 🔀 多地址、多金额的复杂场景

**运行命令**:
```bash
# 运行模糊测试（默认1000次）
forge test --match-contract MyTokenFuzzTest -v

# 自定义运行次数
forge test --match-contract MyTokenFuzzTest -v --fuzz-runs 10000
```

### 3. 不变量测试脚本 (MyTokenInvariant.t.sol)
**目的**: 验证合约的核心不变量（应该始终为真的条件）

**包含不变量**:
1. ✓ 总供应量永不改变
2. ✓ 所有余额之和 ≤ 总供应量
3. ✓ 小数位恒定为18
4. ✓ 代币名称和符号不变
5. ✓ 余额非负
6. ✓ 供应量守恒
7. ✓ 所有者初始余额正确

**运行命令**:
```bash
# 运行不变量测试（默认256次）
forge test --match-contract MyTokenInvariantTest -v

# 自定义测试深度
forge test --match-contract MyTokenInvariantTest -v --invariant-runs 1000
```

## 🚀 快速开始

### 1. 安装Foundry
```bash
curl -L https://foundry.paradigm.xyz | bash
foundryup
```

### 2. 初始化项目结构
```bash
forge init --force
# 或使用现有的foundry.toml配置
```

### 3. 安装OpenZeppelin库
```bash
forge install OpenZeppelin/openzeppelin-contracts
```

### 4. 运行所有测试
```bash
forge test -v
```

### 5. 运行特定测试
```bash
# 普通测试
forge test --match-contract MyTokenTest -v

# 模糊测试
forge test --match-contract MyTokenFuzzTest -v

# 不变量测试
forge test --match-contract MyTokenInvariantTest -v
```

## 📊 测试覆盖率

```bash
# 生成覆盖率报告
forge coverage
```

## 🔍 调试测试

```bash
# 显示详细输出
forge test -v

# 显示超级详细输出（包括事件）
forge test -vvv

# 显示追踪信息
forge test -vvvv

# 运行特定测试
forge test --match-test test_Transfer_Success -v
```

## 📝 foundry.toml 配置建议

```toml
[profile.default]
src = 'src'
test = 'test'
out = 'out'
libs = ['lib']
fuzz = { runs = 1000 }
invariant = { runs = 256, depth = 15 }
```

## 🎯 测试覆盖的功能

| 功能 | 普通测试 | 模糊测试 | 不变量 |
|------|--------|---------|--------|
| 转账 (transfer) | ✅ | ✅ | ✅ |
| 批准 (approve) | ✅ | ✅ | ✅ |
| 代理转账 (transferFrom) | ✅ | ✅ | ✅ |
| 增加授权 (increaseAllowance) | ✅ | ✅ | - |
| 减少授权 (decreaseAllowance) | ✅ | ✅ | - |
| 元数据 (name, symbol, decimals) | ✅ | - | ✅ |
| 余额查询 (balanceOf) | ✅ | ✅ | ✅ |
| 总供应量 (totalSupply) | ✅ | ✅ | ✅ |
| 授权查询 (allowance) | ✅ | ✅ | ✅ |

## 🛡️ 安全测试特点

- **模糊测试**: 自动生成随机输入，发现边界条件漏洞
- **不变量测试**: 持续验证关键不变量，确保合约状态一致性
- **单元测试**: 覆盖常见的成功和失败场景

## 💡 扩展建议

1. **添加更多不变量**: 根据业务逻辑添加自定义不变量
2. **添加事件测试**: 验证正确的事件发出
3. **性能测试**: 测试大量操作的性能
4. **集成测试**: 与其他合约的交互测试

## 🐛 常见问题

### Q: 如何增加模糊测试的运行次数?
A: 使用 `--fuzz-runs` 参数:
```bash
forge test --match-contract MyTokenFuzzTest --fuzz-runs 50000 -v
```

### Q: 不变量测试失败怎么办?
A: 检查 `--invariant-runs` 和 `--invariant-depth` 参数，增加测试深度

### Q: 如何排除某些测试?
A: 使用 `--match-contract` 或 `--match-test` 的反向匹配

---

这些测试为您的ERC20合约提供了全面的测试覆盖，从基本功能到复杂场景！
