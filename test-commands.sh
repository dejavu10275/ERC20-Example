#!/bin/bash
# Foundry ERC20 测试命令参考

echo "=========================================="
echo "Foundry ERC20 测试命令"
echo "=========================================="
echo ""

# 1. 安装依赖
echo "1️⃣  安装OpenZeppelin库:"
echo "   forge install OpenZeppelin/openzeppelin-contracts"
echo ""

# 2. 运行所有测试
echo "2️⃣  运行所有测试:"
echo "   forge test -v"
echo ""

# 3. 运行特定类型测试
echo "3️⃣  运行特定类型的测试:"
echo ""
echo "   📌 普通单元测试:"
echo "      forge test --match-contract MyTokenTest -v"
echo ""
echo "   📌 模糊测试 (1000次):"
echo "      forge test --match-contract MyTokenFuzzTest -v"
echo ""
echo "   📌 模糊测试 (自定义次数):"
echo "      forge test --match-contract MyTokenFuzzTest -v --fuzz-runs 5000"
echo ""
echo "   📌 不变量测试 (256次):"
echo "      forge test --match-contract MyTokenInvariantTest -v"
echo ""
echo "   📌 不变量测试 (自定义深度):"
echo "      forge test --match-contract MyTokenInvariantTest -v --invariant-runs 500 --invariant-depth 20"
echo ""

# 4. 运行特定测试
echo "4️⃣  运行特定的测试函数:"
echo "   forge test --match-test test_Transfer_Success -v"
echo ""

# 5. 生成覆盖率报告
echo "5️⃣  生成测试覆盖率报告:"
echo "   forge coverage"
echo ""

# 6. 显示详细输出
echo "6️⃣  显示不同级别的详细输出:"
echo "   -v    : 显示测试名称和状态"
echo "   -vv   : 显示失败的断言和堆栈跟踪"
echo "   -vvv  : 显示失败和成功的所有信息"
echo "   -vvvv : 显示所有关于调用的信息"
echo "   -vvvvv: 显示所有关于堆栈的信息"
echo ""

# 7. 清理和重建
echo "7️⃣  清理和重建:"
echo "   forge clean      # 清理编译输出"
echo "   forge build      # 编译合约"
echo ""

# 8. 调试失败的测试
echo "8️⃣  调试失败的测试:"
echo "   forge test --match-test test_name -vvv"
echo "   forge test --match-test test_name --gas-report"
echo ""

# 9. 查看Gas使用
echo "9️⃣  查看Gas使用情况:"
echo "   forge test --gas-report"
echo ""

# 10. 并行执行
echo "🔟 并行执行测试:"
echo "   forge test --parallel"
echo ""

echo "=========================================="
echo "更多信息请参考 TESTING_GUIDE.md"
echo "=========================================="
