# HuluEA_V54_LongBias 版本说明

## 版本简介

HuluEA_V54_LongBias是基于HuluEA_V53_CurrentBalanceDD的做多偏好优化版本，主要改动是**调整做多/做空信号权重，做多信号权重 > 做空信号权重**，以适应缓慢上涨的市场环境。

## 主要改动

### 1. 新增多头偏好参数

```mql5
// V5.4新增：做多偏好系数
input double InpLongBiasCoefficient = 1.5;      // 做多信号增强系数 (1.0-3.0)
input double InpShortBiasCoefficient = 0.7;     // 做空信号减弱系数 (0.1-1.0)
```

### 2. 调整多周期趋势阈值

```mql5
// V5.4新增：多周期趋势调整
input int    InpMTF_UpTrendThreshold = 30;      // 上涨趋势阈值 (降低，更容易确认)
input int    InpMTF_DownTrendThreshold = 50;    // 下跌趋势阈值 (提高，更难确认)
```

### 3. 降低布林带宽度要求

```mql5
input double InpMinBBWidth = 0.005;             // V5.4：降低布林带宽度要求 (0.015->0.005)
```

### 4. 优化入场条件

**做多信号增强：**
- BREAKOUT_UP: RSI阈值 45→40 (更容易确认)
- RANGE_UP: 条件更宽松

**做空信号减弱：**
- BREAKOUT_DOWN: RSI阈值 55→50 (更难确认)
- RANGE_DOWN: 条件更严格

### 5. 应用做多偏好到多周期趋势计算

```mql5
// V5.4优化：应用做多偏好系数
double biasedM5Up = m5Up * InpLongBiasCoefficient;
double biasedM5Down = m5Down * InpShortBiasCoefficient;
double biasedM15Up = m15Up * InpLongBiasCoefficient;
double biasedM15Down = m15Down * InpShortBiasCoefficient;
double biasedM30Up = m30Up * InpLongBiasCoefficient;
double biasedM30Down = m30Down * InpShortBiasCoefficient;
double biasedH1Up = h1Up * InpLongBiasCoefficient;
double biasedH1Down = h1Down * InpShortBiasCoefficient;

// 计算加权平均
currentMTFTrend.upScore = biasedM5Up * InpMTF_Weight_M5 + biasedM15Up * InpMTF_Weight_M15 +
                          biasedM30Up * InpMTF_Weight_M30 + biasedH1Up * InpMTF_Weight_H1;
currentMTFTrend.downScore = biasedM5Down * InpMTF_Weight_M5 + biasedM15Down * InpMTF_Weight_M15 +
                            biasedM30Down * InpMTF_Weight_M30 + biasedH1Down * InpMTF_Weight_H1;
```

## 参数说明

| 参数名称 | 默认值 | 说明 |
|---------|--------|------|
| LongBiasCoefficient | 1.5 | 做多信号增强系数 (1.0-3.0) |
| ShortBiasCoefficient | 0.7 | 做空信号减弱系数 (0.1-1.0) |
| MTF_UpTrendThreshold | 30 | 上涨趋势确认阈值 (降低) |
| MTF_DownTrendThreshold | 50 | 下跌趋势确认阈值 (提高) |
| MinBBWidth | 0.005 | 布林带宽度 (降低: 0.015→0.005) |
| MaxDrawdownPercent | 5.0 | 每日最大回撤（相对于当天初始余额） |
| MaxTradesPerDay | 10 | 每日最大交易次数 |
| MaxOrders | 3 | 最大同时持仓单数 |
| StopLossPoints | 350 | 止损点数 |
| TakeProfitPoints | 1200 | 止盈点数 |

## 回撤计算

V5.4继承V5.3的回撤计算方式：
- 基于当天初始余额的5%
- 回撤 = |当前余额 - 当天初始余额| / 当天初始余额 × 100

## 策略优化逻辑

### V5.3 问题分析

在缓慢上涨市场（日均涨0.16%）中：
- 做多: 553笔 (56.2%)
- 做空: 431笔 (43.8%)
- 问题：做空比例太高，在上涨市场做空必然亏损

### V5.4 解决方案

1. **做多信号增强（1.5倍）**
   - 上涨趋势得分 × 1.5
   - 更容易确认上涨信号

2. **做空信号减弱（0.7倍）**
   - 下跌趋势得分 × 0.7
   - 更难确认下跌信号

3. **降低上涨阈值（30 vs V5.3的40）**
   - 更容易确认上涨趋势

4. **提高下跌阈值（50 vs V5.3的40）**
   - 更难确认下跌趋势

5. **降低BB宽度要求（0.005 vs V5.3的0.015）**
   - 增加交易机会

## 文件清单

```
/home/shengdaolin/HuluEA/
├── HuluEA_V54_LongBias.mq5              # V5.4 EA代码
├── backtest_hulea_v54_long_bias.py      # V5.4回测脚本
├── README_v54_LongBias.md               # 本文档
└── 其他版本文件...
```

## 使用说明

### 安装

1. 将 `HuluEA_V54_LongBias.mq5` 复制到 MT5 的 `MQL5/Experts` 目录
2. 在 MT5 中编译 EA
3. 在 XAUUSD 图表上加载 EA
4. 开始自动交易

### 参数调整建议

| 市场类型 | LongBias | ShortBias | UpTrendThreshold | DownTrendThreshold |
|---------|----------|-----------|-----------------|-------------------|
| 缓慢上涨 | 1.5-2.0 | 0.5-0.8 | 25-35 | 45-55 |
| 震荡市场 | 1.0-1.2 | 0.8-1.0 | 30-40 | 30-40 |
| 快速下跌 | 0.7-1.0 | 1.0-1.5 | 45-55 | 25-35 |

### 显示面板

V5.4 Display面板新增做多偏好显示：
```
做多偏好: 1.5x | 做空减弱: 0.7x
```

### 注意事项

1. 本版本主要优化做多/做空信号权重
2. 适合缓慢上涨的市场环境
3. 在单边下跌市场可能表现不佳
4. 建议根据市场情况调整偏好系数

## 免责声明

本版本优化基于特定数据集的回测结果。不同市场环境下表现可能差异较大。使用本EA进行实盘交易的风险由使用者自行承担。