//+------------------------------------------------------------------+
//|                                   HuluEA_V1.0.1_Enhanced.mq5 |
//|                                          HuluEA葫芦智能交易系统   |
//|          V1.0.1_Enhanced - 长周期趋势增强版 (15分钟+1小时趋势判断)            |
//+------------------------------------------------------------------+
#property copyright "HuluEA Trading System V1.0.1_Enhanced"
#property link      ""
#property version   "V1.0.1_Enhanced"
#property strict

#include <Trade\Trade.mqh>

//+------------------------------------------------------------------+
//| 输入参数                                                           |
//+------------------------------------------------------------------+
// 基础配置
input string InpSymbol = "XAUUSD";              // 交易品种
input int    InpMagicNumber = 20260408;         // MagicNumber
input string InpOrderComment = "HuluEA_V1.0.1_Enhanced";    // 订单注释

// 交易周期 - 主交易周期
input ENUM_TIMEFRAMES InpTradeTimeframe = PERIOD_M5;  // 交易周期 (M5)

// V1.0.1_Enhanced 新增：长周期趋势判断参数
input bool   InpUseLongTermTrend = true;               // 启用长周期趋势判断
input bool   InpRequireTrendAlignment = true;          // 要求多周期趋势一致

// V1.0.1_Enhanced 动态手数管理
input double InpMinLot = 0.01;                  // 最小交易手
input double InpMaxLot = 0.10;                  // 最大交易手
input int    InpMaxOrders = 3;                  // 最多同时持仓单数
input double InpMaxLossPercent = 0.3;           // 每单最大损失(资金百分比)
input double InpMaxDrawdownPercent = 5.0;       // 每日最大回撤幅度

// 动态手数阈值
input double InpBalanceThreshold1 = 300;       // 本金阈值1 -> 0.01手
input double InpBalanceThreshold2 = 1000;      // 本金阈值2 -> 0.02手
input double InpBalanceThreshold3 = 2000;      // 本金阈值3 -> 0.03手
input double InpBalanceThreshold4 = 5000;      // 本金阈值4 -> 0.05手
input double InpBalanceThreshold5 = 10000;     // 本金阈值5 -> 0.10手

// ============ 5分钟周期技术指标 ============
input ENUM_TIMEFRAMES InpRSI_Timeframe = PERIOD_M5;      // RSI周期
input int    InpRSI_Period = 14;                // RSI周期
input int    InpRSI_Overbought = 70;           // RSI超买线
input int    InpRSI_Oversold = 30;             // RSI超卖线

input ENUM_TIMEFRAMES InpMACD_Timeframe = PERIOD_M5;     // MACD周期
input int    InpMACD_FastPeriod = 12;          // MACD快线周期
input int    InpMACD_SlowPeriod = 26;          // MACD慢线周期
input int    InpMACD_SignalPeriod = 9;         // MACD信号线周期

input ENUM_TIMEFRAMES InpKDJ_Timeframe = PERIOD_M5;     // KDJ周期
input int    InpKDJ_KPeriod = 9;               // KDJ K线周期
input int    InpKDJ_DPeriod = 3;               // KDJ D线周期
input int    InpKDJ_JPeriod = 3;               // KDJ J线周期

input ENUM_TIMEFRAMES InpBB_Timeframe = PERIOD_M5;      // 布林带周期
input int    InpBB_Period = 20;                // 布林带周期
input double InpBB_Deviation = 2.5;            // 布林带偏差

input ENUM_TIMEFRAMES InpATR_Timeframe = PERIOD_M5;      // ATR周期
input int    InpATR_Period = 14;                // ATR周期

// ============ V1.0.1_Enhanced 新增：15分钟周期技术指标 ============
input bool   InpUseM15Timeframe = true;        // 使用15分钟周期
input ENUM_TIMEFRAMES InpM15_RSITimeframe = PERIOD_M15;    // M15 RSI周期
input int    InpM15_RSIPeriod = 14;            // M15 RSI周期
input int    InpM15_RSIOverbought = 70;        // M15 RSI超买线
input int    InpM15_RSIOversold = 30;          // M15 RSI超卖线

input ENUM_TIMEFRAMES InpM15_MACDTimeframe = PERIOD_M15;   // M15 MACD周期
input int    InpM15_MACDFastPeriod = 12;       // M15 MACD快线周期
input int    InpM15_MACDSlowPeriod = 26;       // M15 MACD慢线周期
input int    InpM15_MACDSignalPeriod = 9;      // M15 MACD信号线周期

input ENUM_TIMEFRAMES InpM15_EMATimeframe = PERIOD_M15;    // M15 EMA周期
input int    InpM15_EMAPeriod = 50;            // M15 EMA周期 (长周期趋势)

input ENUM_TIMEFRAMES InpM15_ATRTimeframe = PERIOD_M15;    // M15 ATR周期
input int    InpM15_ATRPeriod = 14;            // M15 ATR周期

// ============ V1.0.1_Enhanced 新增：1小时周期技术指标 ============
input bool   InpUseH1Timeframe = true;         // 使用1小时周期
input ENUM_TIMEFRAMES InpH1_RSITimeframe = PERIOD_H1;      // H1 RSI周期
input int    InpH1_RSIPeriod = 14;             // H1 RSI周期
input int    InpH1_RSIOverbought = 70;         // H1 RSI超买线
input int    InpH1_RSIOversold = 30;           // H1 RSI超卖线

input ENUM_TIMEFRAMES InpH1_MACDTimeframe = PERIOD_H1;     // H1 MACD周期
input int    InpH1_MACDFastPeriod = 12;        // H1 MACD快线周期
input int    InpH1_MACDSlowPeriod = 26;        // H1 MACD慢线周期
input int    InpH1_MACDSignalPeriod = 9;       // H1 MACD信号线周期

input ENUM_TIMEFRAMES InpH1_EMATimeframe = PERIOD_H1;      // H1 EMA周期
input int    InpH1_EMAPeriod = 50;             // H1 EMA周期 (长周期趋势)
input int    InpH1_EMA200Period = 200;         // H1 EMA200周期 (超长周期趋势)

input ENUM_TIMEFRAMES InpH1_ATRTimeframe = PERIOD_H1;      // H1 ATR周期
input int    InpH1_ATRPeriod = 14;             // H1 ATR周期

// 交易时间设置 - 全天24小时
input int    InpTradeStartHour = 0;            // 交易开始小时 (UTC) - 全天交易
input int    InpTradeEndHour = 24;             // 交易结束小时 (UTC) - 全天交易

// 风险管理 - V1.0.1_Enhanced盈亏因子优化版
input int    InpStopLossPoints = 350;          // 止损点数
input int    InpTakeProfitPoints = 1200;       // 止盈点数
input bool   InpUseATR = true;                 // 使用ATR动态止损
input double InpATR_Multiplier = 1.5;          // ATR止损倍数
input double InpATR_TP_Multiplier = 3.5;       // ATR止盈倍数
input bool   InpDynamicSL = true;              // 启用动态止损
input bool   InpUseTrailingStop = true;        // 启用移动止损
input int    InpTrailingStopPoints = 350;      // 移动止损距离
input int    InpMinProfitForTrailing = 800;    // 移动止损触发点

// 入场过滤条件
input double InpMinBBWidth = 0.015;             // 最小布林带宽度
input int    InpConsecutiveLosses = 4;         // 连续亏损后停止交易

// 每日交易频率控制
input int    InpMaxTradesPerDay = 10;           // 每天最大交易次数
input int    InpMinTradesPerDay = 1;            // 每天最小交易次数

// V1.0.1_Enhanced 新增：单边趋势策略参数
input double InpTrendStrengthThreshold = 60;    // 趋势强度阈值 (0-100)
input int    InpTrendConfirmationBars = 3;      // 趋势确认K线数
input double InpLongTermTrendWeight = 0.6;      // 长周期趋势权重 (0-1)

//+------------------------------------------------------------------+
//| 全局变量                                                           |
//+------------------------------------------------------------------+
CTrade trade;

// 5分钟指标句柄
int rsiHandle;
int macdHandle;
int kdjHandle;
int bbHandle;
int atrHandle;

// 15分钟指标句柄
int m15_rsiHandle;
int m15_macdHandle;
int m15_emaHandle;
int m15_atrHandle;

// 1小时指标句柄
int h1_rsiHandle;
int h1_macdHandle;
int h1_emaHandle;
int h1_ema200Handle;
int h1_atrHandle;

// 5分钟指标值
double rsiValue[];
double macdMain[];
double macdSignal[];
double macdHistogram[];
double kdjK[];
double kdjD[];
double kdjJ[];
double bbUpper[];
double bbMiddle[];
double bbLower[];
double atrValue[];

// 15分钟指标值
double m15_rsiValue[];
double m15_macdMain[];
double m15_macdSignal[];
double m15_macdHistogram[];
double m15_emaValue[];
double m15_atrValue[];

// 1小时指标值
double h1_rsiValue[];
double h1_macdMain[];
double h1_macdSignal[];
double h1_macdHistogram[];
double h1_emaValue[];
double h1_ema200Value[];
double h1_atrValue[];

// 趋势状态
enum TREND_STATE {
    TREND_STRONG_UP,           // 强上涨
    TREND_UP,                  // 上涨
    TREND_NEUTRAL,             // 中性
    TREND_DOWN,                // 下跌
    TREND_STRONG_DOWN          // 强下跌
};

// 多周期趋势结构
struct MultiTimeframeTrend {
    TREND_STATE m5Trend;       // 5分钟趋势
    TREND_STATE m15Trend;      // 15分钟趋势
    TREND_STATE h1Trend;       // 1小时趋势
    TREND_STATE h1LongTrend;   // 1小时长趋势 (EMA200)
    double overallScore;       // 综合评分 (-100 到 100)
};

MultiTimeframeTrend currentTrend;

// 行情类型
enum MARKET_TYPE {
    MARKET_SINGLE_UP,          // 单边上涨
    MARKET_SINGLE_DOWN,        // 单边下跌
    MARKET_BOX_RANGE,          // 箱体震荡
    MARKET_RANGE_UP,           // 震荡上涨
    MARKET_RANGE_DOWN,         // 震荡下跌
    MARKET_BREAKOUT_UP,        // 向上突破
    MARKET_BREAKOUT_DOWN,      // 向下突破
    MARKET_UNKNOWN             // 未知
};

MARKET_TYPE currentMarketType = MARKET_UNKNOWN;
datetime lastMarketCheck = 0;

// 风险管理变量
double dailyEquity = 0;
double dailyHighEquity = 0;
double dailyLowEquity = 0;
int consecutiveLosses = 0;
datetime lastTradeTime = 0;
bool tradingHalted = false;

// 每日交易统计
int dailyTradeCount = 0;
datetime currentDay = 0;

// 持仓跟踪
struct PositionInfo {
    double entryPrice;
    double highestProfit;
    bool trailingActivated;
    int entryIndex;
};
PositionInfo positionInfos[];

//+------------------------------------------------------------------+
//| Expert initialization function                                     |
//+------------------------------------------------------------------+
int OnInit()
{
    // 设置交易参数
    trade.SetExpertMagicNumber(InpMagicNumber);
    trade.SetDeviationInPoints(50);
    trade.SetTypeFilling(ORDER_FILLING_IOC);

    // 初始化5分钟指标句柄
    rsiHandle = iRSI(InpSymbol, InpRSI_Timeframe, InpRSI_Period, PRICE_CLOSE);
    macdHandle = iMACD(InpSymbol, InpMACD_Timeframe, InpMACD_FastPeriod,
                       InpMACD_SlowPeriod, InpMACD_SignalPeriod, PRICE_CLOSE);
    kdjHandle = iStochastic(InpSymbol, InpKDJ_Timeframe, InpKDJ_KPeriod,
                           InpKDJ_DPeriod, InpKDJ_JPeriod, MODE_SMA, STO_LOWHIGH);
    bbHandle = iBands(InpSymbol, InpBB_Timeframe, InpBB_Period, 0,
                     InpBB_Deviation, PRICE_CLOSE);
    atrHandle = iATR(InpSymbol, InpATR_Timeframe, InpATR_Period);

    // 初始化15分钟指标句柄
    if(InpUseM15Timeframe)
    {
        m15_rsiHandle = iRSI(InpSymbol, InpM15_RSITimeframe, InpM15_RSIPeriod, PRICE_CLOSE);
        m15_macdHandle = iMACD(InpSymbol, InpM15_MACDTimeframe, InpM15_MACDFastPeriod,
                               InpM15_MACDSlowPeriod, InpM15_MACDSignalPeriod, PRICE_CLOSE);
        m15_emaHandle = iMA(InpSymbol, InpM15_EMATimeframe, InpM15_EMAPeriod, 0, MODE_EMA, PRICE_CLOSE);
        m15_atrHandle = iATR(InpSymbol, InpM15_ATRTimeframe, InpM15_ATRPeriod);
    }

    // 初始化1小时指标句柄
    if(InpUseH1Timeframe)
    {
        h1_rsiHandle = iRSI(InpSymbol, InpH1_RSITimeframe, InpH1_RSIPeriod, PRICE_CLOSE);
        h1_macdHandle = iMACD(InpSymbol, InpH1_MACDTimeframe, InpH1_MACDFastPeriod,
                              InpH1_MACDSlowPeriod, InpH1_MACDSignalPeriod, PRICE_CLOSE);
        h1_emaHandle = iMA(InpSymbol, InpH1_EMATimeframe, InpH1_EMAPeriod, 0, MODE_EMA, PRICE_CLOSE);
        h1_ema200Handle = iMA(InpSymbol, InpH1_EMATimeframe, InpH1_EMA200Period, 0, MODE_EMA, PRICE_CLOSE);
        h1_atrHandle = iATR(InpSymbol, InpH1_ATRTimeframe, InpH1_ATRPeriod);
    }

    // 检查指标句柄有效性
    bool handlesValid = true;
    if(rsiHandle == INVALID_HANDLE || macdHandle == INVALID_HANDLE ||
       kdjHandle == INVALID_HANDLE || bbHandle == INVALID_HANDLE ||
       atrHandle == INVALID_HANDLE)
    {
        handlesValid = false;
    }

    if(InpUseM15Timeframe)
    {
        if(m15_rsiHandle == INVALID_HANDLE || m15_macdHandle == INVALID_HANDLE ||
           m15_emaHandle == INVALID_HANDLE || m15_atrHandle == INVALID_HANDLE)
        {
            handlesValid = false;
        }
    }

    if(InpUseH1Timeframe)
    {
        if(h1_rsiHandle == INVALID_HANDLE || h1_macdHandle == INVALID_HANDLE ||
           h1_emaHandle == INVALID_HANDLE || h1_ema200Handle == INVALID_HANDLE ||
           h1_atrHandle == INVALID_HANDLE)
        {
            handlesValid = false;
        }
    }

    if(!handlesValid)
    {
        Print("指标初始化失败!");
        return(INIT_FAILED);
    }

    // 设置数组 - 5分钟
    ArraySetAsSeries(rsiValue, true);
    ArraySetAsSeries(macdMain, true);
    ArraySetAsSeries(macdSignal, true);
    ArraySetAsSeries(macdHistogram, true);
    ArraySetAsSeries(kdjK, true);
    ArraySetAsSeries(kdjD, true);
    ArraySetAsSeries(kdjJ, true);
    ArraySetAsSeries(bbUpper, true);
    ArraySetAsSeries(bbMiddle, true);
    ArraySetAsSeries(bbLower, true);
    ArraySetAsSeries(atrValue, true);

    // 设置数组 - 15分钟
    if(InpUseM15Timeframe)
    {
        ArraySetAsSeries(m15_rsiValue, true);
        ArraySetAsSeries(m15_macdMain, true);
        ArraySetAsSeries(m15_macdSignal, true);
        ArraySetAsSeries(m15_macdHistogram, true);
        ArraySetAsSeries(m15_emaValue, true);
        ArraySetAsSeries(m15_atrValue, true);
    }

    // 设置数组 - 1小时
    if(InpUseH1Timeframe)
    {
        ArraySetAsSeries(h1_rsiValue, true);
        ArraySetAsSeries(h1_macdMain, true);
        ArraySetAsSeries(h1_macdSignal, true);
        ArraySetAsSeries(h1_macdHistogram, true);
        ArraySetAsSeries(h1_emaValue, true);
        ArraySetAsSeries(h1_ema200Value, true);
        ArraySetAsSeries(h1_atrValue, true);
    }

    // 初始化每日权益
    dailyEquity = AccountInfoDouble(ACCOUNT_EQUITY);
    dailyHighEquity = dailyEquity;
    dailyLowEquity = dailyEquity;

    // 初始化持仓信息数组
    ArrayResize(positionInfos, 0);

    // 初始化趋势结构
    currentTrend.m5Trend = TREND_NEUTRAL;
    currentTrend.m15Trend = TREND_NEUTRAL;
    currentTrend.h1Trend = TREND_NEUTRAL;
    currentTrend.h1LongTrend = TREND_NEUTRAL;
    currentTrend.overallScore = 0;

    // 获取当前日期
    MqlDateTime dt;
    TimeCurrent(dt);
    currentDay = StringToTime(StringFormat(dt.year, "-", dt.mon, "-", dt.day));

    Print("HuluEA V1.0.1_Enhanced 初始化成功! Symbol: ", InpSymbol, ", Magic: ", InpMagicNumber);
    Print("特性: 动态手数管理 (0.01-0.10), 24小时全天交易");
    Print("V1.0.1_Enhanced新增: 15分钟+1小时长周期趋势判断, 单边趋势策略优化");
    Print("止盈止损优化: 止损350点, 止盈1200点, ATR盈亏比3.5:1, 移动止损350点");
    return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                   |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
    // 释放5分钟指标句柄
    IndicatorRelease(rsiHandle);
    IndicatorRelease(macdHandle);
    IndicatorRelease(kdjHandle);
    IndicatorRelease(bbHandle);
    IndicatorRelease(atrHandle);

    // 释放15分钟指标句柄
    if(InpUseM15Timeframe)
    {
        IndicatorRelease(m15_rsiHandle);
        IndicatorRelease(m15_macdHandle);
        IndicatorRelease(m15_emaHandle);
        IndicatorRelease(m15_atrHandle);
    }

    // 释放1小时指标句柄
    if(InpUseH1Timeframe)
    {
        IndicatorRelease(h1_rsiHandle);
        IndicatorRelease(h1_macdHandle);
        IndicatorRelease(h1_emaHandle);
        IndicatorRelease(h1_ema200Handle);
        IndicatorRelease(h1_atrHandle);
    }

    ArrayResize(positionInfos, 0);
    Print("HuluEA V1.0.1_Enhanced 已卸载");
}

//+------------------------------------------------------------------+
//| Expert tick function                                               |
//+------------------------------------------------------------------+
void OnTick()
{
    // 检查是否是新的一天
    CheckNewDay();

    // 更新每日权益
    UpdateDailyEquity();

    // 检查每日回撤
    if(CheckDailyDrawdown())
    {
        Print("达到每日最大回撤限制,停止交易!");
        tradingHalted = true;
        return;
    }
    else
    {
        tradingHalted = false;
    }

    // 检查连续亏损
    if(consecutiveLosses >= InpConsecutiveLosses)
    {
        static datetime lossHaltTime = 0;
        if(lossHaltTime == 0)
        {
            lossHaltTime = TimeCurrent();
            Print("连续亏损 ", consecutiveLosses, " 次,暂停交易30分钟");
        }
        else if(TimeCurrent() - lossHaltTime > 30 * 60)
        {
            consecutiveLosses = 0;
            lossHaltTime = 0;
            Print("恢复交易");
        }
        return;
    }

    // 检查交易时间 - 全天24小时
    if(!CheckTradingTime())
    {
        return;
    }

    // 更新指标数据
    if(!UpdateIndicators())
    {
        return;
    }

    // V1.0.1_Enhanced 新增：更新多周期趋势
    if(InpUseLongTermTrend)
    {
        UpdateMultiTimeframeTrend();
    }

    // 判断市场类型
    if(TimeCurrent() - lastMarketCheck > PeriodSeconds(InpTradeTimeframe))
    {
        currentMarketType = DetermineMarketType();
        lastMarketCheck = TimeCurrent();
    }

    // 根据市场类型执行交易逻辑
    ExecuteTradeLogic();

    // 管理现有持仓
    ManagePositions();
}

//+------------------------------------------------------------------+
//| 检查是否是新的一天                                                   |
//+------------------------------------------------------------------+
void CheckNewDay()
{
    MqlDateTime dt;
    TimeCurrent(dt);
    datetime todayDate = StringToTime(StringFormat(dt.year, "-", dt.mon, "-", dt.day));

    if(todayDate != currentDay)
    {
        currentDay = todayDate;
        dailyEquity = AccountInfoDouble(ACCOUNT_EQUITY);
        dailyHighEquity = dailyEquity;
        dailyLowEquity = dailyEquity;
        dailyTradeCount = 0;
        consecutiveLosses = 0;

        Print("新的一天开始,日期: ", TimeToString(todayDate, TIME_DATE), ", 初始权益: ", dailyEquity);
    }
}

//+------------------------------------------------------------------+
//| 更新每日权益                                                        |
//+------------------------------------------------------------------+
void UpdateDailyEquity()
{
    double currentEquity = AccountInfoDouble(ACCOUNT_EQUITY);
    if(currentEquity > dailyHighEquity)
        dailyHighEquity = currentEquity;
    if(currentEquity < dailyLowEquity)
        dailyLowEquity = currentEquity;
}

//+------------------------------------------------------------------+
//| 检查每日回撤                                                        |
//+------------------------------------------------------------------+
bool CheckDailyDrawdown()
{
    double currentEquity = AccountInfoDouble(ACCOUNT_EQUITY);
    if(dailyHighEquity == 0) return false;
    double drawdown = (dailyHighEquity - currentEquity) / dailyHighEquity * 100;
    return drawdown >= InpMaxDrawdownPercent;
}

//+------------------------------------------------------------------+
//| 检查交易时间 - 全天24小时                                             |
//+------------------------------------------------------------------+
bool CheckTradingTime()
{
    MqlDateTime dt;
    TimeCurrent(dt);
    int hour = dt.hour;

    return (hour >= InpTradeStartHour && hour < InpTradeEndHour);
}

//+------------------------------------------------------------------+
//| 更新指标数据                                                        |
//+------------------------------------------------------------------+
bool UpdateIndicators()
{
    // 更新5分钟指标
    if(CopyBuffer(rsiHandle, 0, 0, 5, rsiValue) < 5) return false;
    if(CopyBuffer(macdHandle, 0, 0, 5, macdMain) < 5) return false;
    if(CopyBuffer(macdHandle, 1, 0, 5, macdSignal) < 5) return false;
    if(CopyBuffer(kdjHandle, 0, 0, 5, kdjK) < 5) return false;
    if(CopyBuffer(kdjHandle, 1, 0, 5, kdjD) < 5) return false;
    if(CopyBuffer(kdjHandle, 2, 0, 5, kdjJ) < 5) return false;
    if(CopyBuffer(bbHandle, 0, 0, 5, bbMiddle) < 5) return false;
    if(CopyBuffer(bbHandle, 1, 0, 5, bbUpper) < 5) return false;
    if(CopyBuffer(bbHandle, 2, 0, 5, bbLower) < 5) return false;
    if(CopyBuffer(atrHandle, 0, 0, 5, atrValue) < 5) return false;

    // 计算MACD柱状图
    for(int i = 0; i < 5; i++)
    {
        macdHistogram[i] = macdMain[i] - macdSignal[i];
    }

    // 更新15分钟指标
    if(InpUseM15Timeframe)
    {
        if(CopyBuffer(m15_rsiHandle, 0, 0, 5, m15_rsiValue) < 5) return false;
        if(CopyBuffer(m15_macdHandle, 0, 0, 5, m15_macdMain) < 5) return false;
        if(CopyBuffer(m15_macdHandle, 1, 0, 5, m15_macdSignal) < 5) return false;
        if(CopyBuffer(m15_emaHandle, 0, 0, 5, m15_emaValue) < 5) return false;
        if(CopyBuffer(m15_atrHandle, 0, 0, 5, m15_atrValue) < 5) return false;

        for(int i = 0; i < 5; i++)
        {
            m15_macdHistogram[i] = m15_macdMain[i] - m15_macdSignal[i];
        }
    }

    // 更新1小时指标
    if(InpUseH1Timeframe)
    {
        if(CopyBuffer(h1_rsiHandle, 0, 0, 5, h1_rsiValue) < 5) return false;
        if(CopyBuffer(h1_macdHandle, 0, 0, 5, h1_macdMain) < 5) return false;
        if(CopyBuffer(h1_macdHandle, 1, 0, 5, h1_macdSignal) < 5) return false;
        if(CopyBuffer(h1_emaHandle, 0, 0, 5, h1_emaValue) < 5) return false;
        if(CopyBuffer(h1_ema200Handle, 0, 0, 5, h1_ema200Value) < 5) return false;
        if(CopyBuffer(h1_atrHandle, 0, 0, 5, h1_atrValue) < 5) return false;

        for(int i = 0; i < 5; i++)
        {
            h1_macdHistogram[i] = h1_macdMain[i] - h1_macdSignal[i];
        }
    }

    return true;
}

//+------------------------------------------------------------------+
//| V1.0.1_Enhanced 新增：判断单个周期的趋势状态                                     |
//+------------------------------------------------------------------+
TREND_STATE DetermineTrendState(ENUM_TIMEFRAMES timeframe,
                                double &rsiArray[], double &macdMainArray[],
                                double &macdSignalArray[], double &emaArray[],
                                double &ema200Array[], double &atrArray[],
                                bool useEMA200 = false)
{
    if(ArraySize(rsiArray) < 3) return TREND_NEUTRAL;

    double currRSI = rsiArray[0];
    double currMACD = macdMainArray[0];
    double currMACDSignal = macdSignalArray[0];
    double currMACDHist = currMACD - currMACDSignal;
    double prevMACDHist = macdMainArray[1] - macdSignalArray[1];

    double price = SymbolInfoDouble(InpSymbol, SYMBOL_BID);
    double currEMA = (ArraySize(emaArray) > 0) ? emaArray[0] : 0;
    double prevEMA = (ArraySize(emaArray) > 1) ? emaArray[1] : 0;
    double currEMA200 = (useEMA200 && ArraySize(ema200Array) > 0) ? ema200Array[0] : 0;

    // 趋势强度评分
    double trendScore = 0;

    // RSI评分
    if(currRSI > 60) trendScore += 15;
    else if(currRSI > 50) trendScore += 5;
    else if(currRSI < 40) trendScore -= 15;
    else if(currRSI < 50) trendScore -= 5;

    // MACD评分
    if(currMACD > 0 && currMACD > currMACDSignal) trendScore += 20;
    else if(currMACD > 0) trendScore += 5;
    else if(currMACD < 0 && currMACD < currMACDSignal) trendScore -= 20;
    else if(currMACD < 0) trendScore -= 5;

    // MACD柱状图趋势
    if(currMACDHist > prevMACDHist && currMACDHist > 0) trendScore += 15;
    else if(currMACDHist < prevMACDHist && currMACDHist < 0) trendScore -= 15;

    // EMA趋势
    if(ArraySize(emaArray) > 1)
    {
        if(currEMA > prevEMA && price > currEMA) trendScore += 20;
        else if(currEMA < prevEMA && price < currEMA) trendScore -= 20;
        else if(currEMA > prevEMA) trendScore += 10;
        else trendScore -= 10;
    }

    // EMA200长周期趋势
    if(useEMA200 && currEMA200 > 0)
    {
        if(price > currEMA200) trendScore += 30;
        else trendScore -= 30;
    }

    // 判断趋势状态
    if(trendScore >= 80) return TREND_STRONG_UP;
    if(trendScore >= 40) return TREND_UP;
    if(trendScore > -40 && trendScore < 40) return TREND_NEUTRAL;
    if(trendScore > -80) return TREND_DOWN;
    return TREND_STRONG_DOWN;
}

//+------------------------------------------------------------------+
//| V1.0.1_Enhanced 新增：更新多周期趋势                                            |
//+------------------------------------------------------------------+
void UpdateMultiTimeframeTrend()
{
    // 获取当前价格
    double price = SymbolInfoDouble(InpSymbol, SYMBOL_BID);

    // 判断5分钟趋势
    currentTrend.m5Trend = DetermineTrendState(InpTradeTimeframe,
                                                rsiValue, macdMain, macdSignal,
                                                bbMiddle, bbLower, atrValue);

    // 判断15分钟趋势
    if(InpUseM15Timeframe)
    {
        currentTrend.m15Trend = DetermineTrendState(InpM15_RSITimeframe,
                                                    m15_rsiValue, m15_macdMain, m15_macdSignal,
                                                    m15_emaValue, m15_atrValue, m15_atrValue);
    }
    else
    {
        currentTrend.m15Trend = TREND_NEUTRAL;
    }

    // 判断1小时趋势
    if(InpUseH1Timeframe)
    {
        currentTrend.h1Trend = DetermineTrendState(InpH1_RSITimeframe,
                                                    h1_rsiValue, h1_macdMain, h1_macdSignal,
                                                    h1_emaValue, h1_ema200Value, h1_atrValue, true);
    }
    else
    {
        currentTrend.h1Trend = TREND_NEUTRAL;
    }

    // 计算综合评分
    double score = 0;
    score += GetTrendScore(currentTrend.m5Trend) * 0.2;      // 5分钟权重20%
    score += GetTrendScore(currentTrend.m15Trend) * 0.3;     // 15分钟权重30%
    score += GetTrendScore(currentTrend.h1Trend) * 0.5;      // 1小时权重50%

    currentTrend.overallScore = score;

    // 输出趋势信息（每5分钟）
    static datetime lastTrendPrint = 0;
    if(TimeCurrent() - lastTrendPrint > 300)  // 5分钟
    {
        Print("=== 多周期趋势分析 ===");
        Print("M5趋势: ", GetTrendName(currentTrend.m5Trend));
        Print("M15趋势: ", GetTrendName(currentTrend.m15Trend));
        Print("H1趋势: ", GetTrendName(currentTrend.h1Trend));
        Print("综合评分: ", DoubleToString(currentTrend.overallScore, 1));
        lastTrendPrint = TimeCurrent();
    }
}

//+------------------------------------------------------------------+
//| V1.0.1_Enhanced 新增：获取趋势评分                                               |
//+------------------------------------------------------------------+
double GetTrendScore(TREND_STATE trend)
{
    switch(trend)
    {
        case TREND_STRONG_UP: return 100;
        case TREND_UP: return 60;
        case TREND_NEUTRAL: return 0;
        case TREND_DOWN: return -60;
        case TREND_STRONG_DOWN: return -100;
        default: return 0;
    }
}

//+------------------------------------------------------------------+
//| V1.0.1_Enhanced 新增：获取趋势名称                                               |
//+------------------------------------------------------------------+
string GetTrendName(TREND_STATE trend)
{
    switch(trend)
    {
        case TREND_STRONG_UP: return "强上涨";
        case TREND_UP: return "上涨";
        case TREND_NEUTRAL: return "中性";
        case TREND_DOWN: return "下跌";
        case TREND_STRONG_DOWN: return "强下跌";
        default: return "未知";
    }
}

//+------------------------------------------------------------------+
//| 判断市场类型 (基于5分钟指标)                                          |
//+------------------------------------------------------------------+
MARKET_TYPE DetermineMarketType()
{
    if(ArraySize(rsiValue) < 5) return MARKET_UNKNOWN;

    double currRSI = rsiValue[0];
    double currMACD = macdMain[0];
    double currMACDSignal = macdSignal[0];
    double currMACDHist = macdHistogram[0];
    double prevMACDHist = macdHistogram[1];

    double currKDJ_K = kdjK[0];
    double prevKDJ_K = kdjK[1];
    double currKDJ_D = kdjD[0];
    double prevKDJ_D = kdjD[1];

    double currBBUpper = bbUpper[0];
    double currBBMiddle = bbMiddle[0];
    double currBBLower = bbLower[0];

    double bbWidth = (currBBUpper - currBBLower) / currBBMiddle;

    bool rsiMidRange = (currRSI > 40 && currRSI < 60);
    bool macdUp = (currMACD > currMACDSignal && currMACD > 0);
    bool macdDown = (currMACD < currMACDSignal && currMACD < 0);

    bool kdjGoldenCross = (prevKDJ_K <= prevKDJ_D && currKDJ_K > currKDJ_D);
    bool kdjDeathCross = (prevKDJ_K >= prevKDJ_D && currKDJ_K < currKDJ_D);

    double bid = SymbolInfoDouble(InpSymbol, SYMBOL_BID);
    double ask = SymbolInfoDouble(InpSymbol, SYMBOL_ASK);

    // 单边上涨
    if(currRSI > 50 && macdUp && currKDJ_K > currKDJ_D && bbWidth > InpMinBBWidth)
    {
        return MARKET_SINGLE_UP;
    }

    // 单边下跌
    if(currRSI < 50 && macdDown && currKDJ_K < currKDJ_D && bbWidth > InpMinBBWidth)
    {
        return MARKET_SINGLE_DOWN;
    }

    // 箱体震荡
    if(rsiMidRange && abs(currMACD) < 2 && bbWidth < 0.02)
    {
        return MARKET_BOX_RANGE;
    }

    // 震荡上涨
    if(currRSI > 45 && currRSI < 65 && currMACD > 0 && bbMiddle > iClose(InpSymbol, InpBB_Timeframe, 1, MODE_LOWER, bbMiddle))
    {
        return MARKET_RANGE_UP;
    }

    // 震荡下跌
    if(currRSI > 35 && currRSI < 55 && currMACD < 0 && bbMiddle < iClose(InpSymbol, InpBB_Timeframe, 1, MODE_UPPER, bbMiddle))
    {
        return MARKET_RANGE_DOWN;
    }

    // 向上突破
    if(ask > currBBUpper && macdUp && currRSI > 45)
    {
        return MARKET_BREAKOUT_UP;
    }

    // 向下突破
    if(bid < currBBLower && macdDown && currRSI < 55)
    {
        return MARKET_BREAKOUT_DOWN;
    }

    return MARKET_UNKNOWN;
}

//+------------------------------------------------------------------+
//| 获取当前持仓数量                                                    |
//+------------------------------------------------------------------+
int GetCurrentOrderCount()
{
    int count = 0;
    for(int i = PositionsTotal() - 1; i >= 0; i--)
    {
        if(PositionSelectByTicket(PositionGetTicket(i)))
        {
            if(PositionGetInteger(POSITION_MAGIC) == InpMagicNumber &&
               PositionGetString(POSITION_SYMBOL) == InpSymbol)
            {
                count++;
            }
        }
    }
    return count;
}

//+------------------------------------------------------------------+
//| V1.0.1_Enhanced 新增：检查长周期趋势是否支持交易方向                              |
//+------------------------------------------------------------------+
bool IsTrendAligned(bool isBuy)
{
    if(!InpUseLongTermTrend || !InpRequireTrendAlignment)
        return true;

    double trendStrength = MathAbs(currentTrend.overallScore);

    // 如果趋势强度不足，不交易
    if(trendStrength < InpTrendStrengthThreshold)
        return false;

    // 检查趋势方向
    if(isBuy)
    {
        // 做多需要上升趋势
        if(currentTrend.h1Trend == TREND_DOWN ||
           currentTrend.h1Trend == TREND_STRONG_DOWN)
            return false;

        // 15分钟趋势也需要支持
        if(InpUseM15Timeframe &&
           (currentTrend.m15Trend == TREND_DOWN ||
            currentTrend.m15Trend == TREND_STRONG_DOWN))
            return false;

        // 综合评分需要为正
        if(currentTrend.overallScore < 0)
            return false;
    }
    else
    {
        // 做空需要下降趋势
        if(currentTrend.h1Trend == TREND_UP ||
           currentTrend.h1Trend == TREND_STRONG_UP)
            return false;

        // 15分钟趋势也需要支持
        if(InpUseM15Timeframe &&
           (currentTrend.m15Trend == TREND_UP ||
            currentTrend.m15Trend == TREND_STRONG_UP))
            return false;

        // 综合评分需要为负
        if(currentTrend.overallScore > 0)
            return false;
    }

    return true;
}

//+------------------------------------------------------------------+
//| V1.0.1_Enhanced 新增：获取长周期趋势强度权重                                     |
//+------------------------------------------------------------------+
double GetLongTermTrendWeight()
{
    double strength = MathAbs(currentTrend.overallScore) / 100.0;
    return MathMin(strength, 1.0);
}

//+------------------------------------------------------------------+
//| 动态计算交易手数                                                     |
//+------------------------------------------------------------------+
double CalculateDynamicLotSize()
{
    double accountBalance = AccountInfoDouble(ACCOUNT_BALANCE);

    double lotSize;

    if(accountBalance < InpBalanceThreshold1)
        lotSize = 0.01;
    else if(accountBalance < InpBalanceThreshold2)
        lotSize = 0.02;
    else if(accountBalance < InpBalanceThreshold3)
        lotSize = 0.03;
    else if(accountBalance < InpBalanceThreshold4)
        lotSize = 0.05;
    else if(accountBalance < InpBalanceThreshold5)
    {
        double ratio = (accountBalance - InpBalanceThreshold4) / (InpBalanceThreshold5 - InpBalanceThreshold4);
        lotSize = 0.05 + ratio * 0.05;
    }
    else
        lotSize = InpMaxLot;

    // V1.0.1_Enhanced 新增：根据长周期趋势强度调整手数
    if(InpUseLongTermTrend)
    {
        double trendWeight = GetLongTermTrendWeight();
        double trendMultiplier = 1.0 + (trendWeight - 0.5) * 0.5;  // 0.75x - 1.25x
        lotSize = lotSize * trendMultiplier;
    }

    double riskAmount = accountBalance * (InpMaxLossPercent / 100);
    double stopLossInMoney;
    if(InpUseATR && ArraySize(atrValue) > 0)
    {
        stopLossInMoney = atrValue[0] * InpATR_Multiplier * 100;
    }
    else
    {
        double pointValue = SymbolInfoDouble(InpSymbol, SYMBOL_TRADE_TICK_VALUE);
        double tickSize = SymbolInfoDouble(InpSymbol, SYMBOL_TRADE_TICK_SIZE);
        stopLossInMoney = (InpStopLossPoints * tickSize) / pointValue * 100;
    }

    double maxRiskLot = riskAmount / stopLossInMoney;
    lotSize = MathMin(lotSize, maxRiskLot);

    double minLot = SymbolInfoDouble(InpSymbol, SYMBOL_VOLUME_MIN);
    double maxLot = SymbolInfoDouble(InpSymbol, SYMBOL_VOLUME_MAX);
    double lotStep = SymbolInfoDouble(InpSymbol, SYMBOL_VOLUME_STEP);

    lotSize = MathMax(lotSize, minLot);
    lotSize = MathMin(lotSize, maxLot);
    lotSize = MathFloor(lotSize / lotStep) * lotStep;
    lotSize = MathMax(lotSize, minLot);

    return NormalizeDouble(lotSize, 2);
}

//+------------------------------------------------------------------+
//| 计算动态止损止盈                                                     |
//+------------------------------------------------------------------+
void CalculateDynamicSLTP(bool isBuy, double entryPrice, double &sl, double &tp)
{
    double point = SymbolInfoDouble(InpSymbol, SYMBOL_POINT);
    int digits = SymbolInfoInteger(InpSymbol, SYMBOL_DIGITS);

    double stopLossDistance = InpStopLossPoints * point * 10;
    double takeProfitDistance = InpTakeProfitPoints * point * 10;

    if(InpUseATR && ArraySize(atrValue) > 0)
    {
        stopLossDistance = atrValue[0] * InpATR_Multiplier;
        takeProfitDistance = atrValue[0] * InpATR_TP_Multiplier;
    }

    // V1.0.1_Enhanced 新增：根据长周期趋势强度调整止盈
    if(InpUseLongTermTrend)
    {
        double trendWeight = GetLongTermTrendWeight();
        double tpMultiplier = 1.0 + trendWeight * 0.5;  // 1.0x - 1.5x
        takeProfitDistance = takeProfitDistance * tpMultiplier;
    }

    if(isBuy)
    {
        sl = entryPrice - stopLossDistance;
        tp = entryPrice + takeProfitDistance;
    }
    else
    {
        sl = entryPrice + stopLossDistance;
        tp = entryPrice - takeProfitDistance;
    }

    sl = NormalizeDouble(sl, digits);
    tp = NormalizeDouble(tp, digits);
}

//+------------------------------------------------------------------+
//| 执行交易逻辑 (V1.0.1_Enhanced增强版)                                            |
//+------------------------------------------------------------------+
void ExecuteTradeLogic()
{
    int currentOrders = GetCurrentOrderCount();

    if(currentOrders >= InpMaxOrders || tradingHalted)
    {
        return;
    }

    if(dailyTradeCount >= InpMaxTradesPerDay)
    {
        return;
    }

    if(lastTradeTime > 0 && TimeCurrent() - lastTradeTime < 25 * 60)
    {
        return;
    }

    double bid = SymbolInfoDouble(InpSymbol, SYMBOL_BID);
    double ask = SymbolInfoDouble(InpSymbol, SYMBOL_ASK);
    double sl = 0;
    double tp = 0;
    double lotSize = CalculateDynamicLotSize();

    switch(currentMarketType)
    {
        case MARKET_SINGLE_UP:
            // V1.0.1_Enhanced 增强：单边上涨策略 - 需要长周期趋势支持
            if(!InpUseLongTermTrend || IsTrendAligned(true))
            {
                if(macdHistogram[1] < 0 && macdHistogram[0] > 0 &&
                   rsiValue[1] < 40 && rsiValue[0] > 40 && rsiValue[0] < 65 &&
                   kdjK[1] < kdjD[1] && kdjK[0] > kdjD[0])
                {
                    CalculateDynamicSLTP(true, ask, sl, tp);
                    OpenBuy(lotSize, sl, tp, "单边上涨-M5");
                }
            }
            // V1.0.1_Enhanced 新增：15分钟和1小时级别的回调买入机会
            if(InpUseM15Timeframe && IsTrendAligned(true))
            {
                if(m15_macdHistogram[1] < 0 && m15_macdHistogram[0] > 0 &&
                   m15_rsiValue[0] > 35 && m15_rsiValue[0] < 60)
                {
                    CalculateDynamicSLTP(true, ask, sl, tp);
                    OpenBuy(lotSize, sl, tp, "单边上涨-M15");
                }
            }
            if(InpUseH1Timeframe && IsTrendAligned(true))
            {
                if(h1_macdHistogram[1] < 0 && h1_macdHistogram[0] > 0 &&
                   h1_rsiValue[0] > 40 && h1_rsiValue[0] < 65)
                {
                    CalculateDynamicSLTP(true, ask, sl, tp);
                    OpenBuy(lotSize, sl, tp, "单边上涨-H1");
                }
            }
            break;

        case MARKET_SINGLE_DOWN:
            // V1.0.1_Enhanced 增强：单边下跌策略 - 需要长周期趋势支持
            if(!InpUseLongTermTrend || IsTrendAligned(false))
            {
                if(macdHistogram[1] > 0 && macdHistogram[0] < 0 &&
                   rsiValue[1] > 60 && rsiValue[0] < 60 && rsiValue[0] > 35 &&
                   kdjK[1] > kdjD[1] && kdjK[0] < kdjD[0])
                {
                    CalculateDynamicSLTP(false, bid, sl, tp);
                    OpenSell(lotSize, sl, tp, "单边下跌-M5");
                }
            }
            // V1.0.1_Enhanced 新增：15分钟和1小时级别的反弹卖出机会
            if(InpUseM15Timeframe && IsTrendAligned(false))
            {
                if(m15_macdHistogram[1] > 0 && m15_macdHistogram[0] < 0 &&
                   m15_rsiValue[0] > 40 && m15_rsiValue[0] < 65)
                {
                    CalculateDynamicSLTP(false, bid, sl, tp);
                    OpenSell(lotSize, sl, tp, "单边下跌-M15");
                }
            }
            if(InpUseH1Timeframe && IsTrendAligned(false))
            {
                if(h1_macdHistogram[1] > 0 && h1_macdHistogram[0] < 0 &&
                   h1_rsiValue[0] > 35 && h1_rsiValue[0] < 60)
                {
                    CalculateDynamicSLTP(false, bid, sl, tp);
                    OpenSell(lotSize, sl, tp, "单边下跌-H1");
                }
            }
            break;

        case MARKET_BOX_RANGE:
            // 箱体震荡：不启用长周期趋势判断
            if(ask < bbLower[0] && rsiValue[0] < 35 && kdjK[0] < kdjD[0])
            {
                CalculateDynamicSLTP(true, ask, sl, tp);
                OpenBuy(lotSize, sl, tp, "箱体震荡");
            }
            else if(bid > bbUpper[0] && rsiValue[0] > 65 && kdjK[0] > kdjD[0])
            {
                CalculateDynamicSLTP(false, bid, sl, tp);
                OpenSell(lotSize, sl, tp, "箱体震荡");
            }
            break;

        case MARKET_RANGE_UP:
            // 震荡上涨
            if(ask < bbMiddle[0] && macdMain[0] > 0 && rsiValue[0] > 35)
            {
                CalculateDynamicSLTP(true, ask, sl, tp);
                OpenBuy(lotSize, sl, tp, "震荡上涨");
            }
            break;

        case MARKET_RANGE_DOWN:
            // 震荡下跌
            if(bid > bbMiddle[0] && macdMain[0] < 0 && rsiValue[0] < 65)
            {
                CalculateDynamicSLTP(false, bid, sl, tp);
                OpenSell(lotSize, sl, tp, "震荡下跌");
            }
            break;

        case MARKET_BREAKOUT_UP:
            // 向上突破
            if(ask > bbUpper[0] && macdMain[0] > macdSignal[0] && rsiValue[0] > 45)
            {
                CalculateDynamicSLTP(true, ask, sl, tp);
                OpenBuy(lotSize, sl, tp, "向上突破");
            }
            break;

        case MARKET_BREAKOUT_DOWN:
            // 向下突破
            if(bid < bbLower[0] && macdMain[0] < macdSignal[0] && rsiValue[0] < 55)
            {
                CalculateDynamicSLTP(false, bid, sl, tp);
                OpenSell(lotSize, sl, tp, "向下突破");
            }
            break;

        default:
            break;
    }
}

//+------------------------------------------------------------------+
//| 开多单 (V1.0.1_Enhanced增强版)                                                 |
//+------------------------------------------------------------------+
void OpenBuy(double lotSize, double sl, double tp, string comment)
{
    double ask = SymbolInfoDouble(InpSymbol, SYMBOL_ASK);
    int digits = SymbolInfoInteger(InpSymbol, SYMBOL_DIGITS);

    sl = NormalizeDouble(sl, digits);
    tp = NormalizeDouble(tp, digits);

    if(trade.Buy(lotSize, InpSymbol, ask, sl, tp, comment))
    {
        lastTradeTime = TimeCurrent();
        dailyTradeCount++;
        int barIndex = iBarShift(InpSymbol, PERIOD_M5);

        PositionInfo info;
        info.entryPrice = ask;
        info.highestProfit = 0;
        info.trailingActivated = false;
        info.entryIndex = barIndex;
        int idx = ArraySize(positionInfos);
        ArrayResize(positionInfos, idx + 1);
        positionInfos[idx] = info;

        Print("多单开仓成功! ", comment, " 价格: ", ask, " 手数: ", lotSize, " 止损: ", sl, " 止盈: ", tp);

        // V1.0.1_Enhanced 新增：输出长周期趋势信息
        if(InpUseLongTermTrend)
        {
            Print("长周期趋势: ", GetTrendName(currentTrend.h1Trend), " 评分: ", DoubleToString(currentTrend.overallScore, 1));
        }
    }
    else
    {
        Print("多单开仓失败! 错误: ", GetLastError());
    }
}

//+------------------------------------------------------------------+
//| 开空单 (V1.0.1_Enhanced增强版)                                                 |
//+------------------------------------------------------------------+
void OpenSell(double lotSize, double sl, double tp, string comment)
{
    double bid = SymbolInfoDouble(InpSymbol, SYMBOL_BID);
    int digits = SymbolInfoInteger(InpSymbol, SYMBOL_DIGITS);

    sl = NormalizeDouble(sl, digits);
    tp = NormalizeDouble(tp, digits);

    if(trade.Sell(lotSize, InpSymbol, bid, sl, tp, comment))
    {
        lastTradeTime = TimeCurrent();
        dailyTradeCount++;
        int barIndex = iBarShift(InpSymbol, PERIOD_M5);

        PositionInfo info;
        info.entryPrice = bid;
        info.highestProfit = 0;
        info.trailingActivated = false;
        info.entryIndex = barIndex;
        int idx = ArraySize(positionInfos);
        ArrayResize(positionInfos, idx + 1);
        positionInfos[idx] = info;

        Print("空单开仓成功! ", comment, " 价格: ", bid, " 手数: ", lotSize, " 止损: ", sl, " 止盈: ", tp);

        // V1.0.1_Enhanced 新增：输出长周期趋势信息
        if(InpUseLongTermTrend)
        {
            Print("长周期趋势: ", GetTrendName(currentTrend.h1Trend), " 评分: ", DoubleToString(currentTrend.overallScore, 1));
        }
    }
    else
    {
        Print("空单开仓失败! 错误: ", GetLastError());
    }
}

//+------------------------------------------------------------------+
//| 查找持仓信息                                                        |
//+------------------------------------------------------------------+
int FindPositionInfo(ulong ticket)
{
    for(int i = 0; i < ArraySize(positionInfos); i++)
    {
        if(positionInfos[i].entryPrice > 0)
        {
            return i;
        }
    }
    return -1;
}

//+------------------------------------------------------------------+
//| 移除持仓信息                                                        |
//+------------------------------------------------------------------+
void RemovePositionInfo(int index)
{
    if(index >= 0 && index < ArraySize(positionInfos))
    {
        for(int i = index; i < ArraySize(positionInfos) - 1; i++)
        {
            positionInfos[i] = positionInfos[i + 1];
        }
        ArrayResize(positionInfos, ArraySize(positionInfos) - 1);
    }
}

//+------------------------------------------------------------------+
//| 管理现有持仓 (V1.0.1_Enhanced增强版)                                            |
//+------------------------------------------------------------------+
void ManagePositions()
{
    for(int i = PositionsTotal() - 1; i >= 0; i--)
    {
        if(PositionSelectByTicket(PositionGetTicket(i)))
        {
            if(PositionGetInteger(POSITION_MAGIC) != InpMagicNumber ||
               PositionGetString(POSITION_SYMBOL) != InpSymbol)
                continue;

            ulong ticket = PositionGetInteger(POSITION_TICKET);
            double currentSL = PositionGetDouble(POSITION_SL);
            double currentTP = PositionGetDouble(POSITION_TP);
            double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
            double currentPrice = PositionGetDouble(POSITION_PRICE_CURRENT);
            double point = SymbolInfoDouble(InpSymbol, SYMBOL_POINT);
            int digits = SymbolInfoInteger(InpSymbol, SYMBOL_DIGITS);
            ENUM_POSITION_TYPE posType = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
            double currentLot = PositionGetDouble(POSITION_VOLUME);

            int infoIndex = FindPositionInfo(ticket);

            double profit = 0;
            double profitPercent = 0;
            if(posType == POSITION_TYPE_BUY)
            {
                profit = (currentPrice - openPrice) / point;
                profitPercent = profit / InpTakeProfitPoints * 100;
            }
            else
            {
                profit = (openPrice - currentPrice) / point;
                profitPercent = profit / InpTakeProfitPoints * 100;
            }

            bool closed = false;
            if(profit >= InpTakeProfitPoints || profit <= -InpStopLossPoints)
            {
                closed = true;
            }

            if(closed)
            {
                if(profit <= -InpStopLossPoints)
                {
                    consecutiveLosses++;
                    Print("止损平仓, 连续亏损: ", consecutiveLosses);
                }
                else
                {
                    consecutiveLosses = 0;
                    Print("止盈平仓, 重置连续亏损");
                }

                if(infoIndex >= 0)
                {
                    RemovePositionInfo(infoIndex);
                }
                continue;
            }

            // V1.0.1_Enhanced 新增：根据长周期趋势动态调整止盈
            if(InpUseLongTermTrend && infoIndex >= 0)
            {
                bool trendFavorable = (posType == POSITION_TYPE_BUY && currentTrend.overallScore > 30) ||
                                     (posType == POSITION_TYPE_SELL && currentTrend.overallScore < -30);

                if(trendFavorable && profit > 0)
                {
                    double trendWeight = GetLongTermTrendWeight();
                    double newTPDistance = InpTakeProfitPoints * (1.0 + trendWeight * 0.5) * point * 10;

                    double newTP;
                    if(posType == POSITION_TYPE_BUY)
                    {
                        newTP = NormalizeDouble(openPrice + newTPDistance, digits);
                        if(newTP > currentTP + 50 * point * 10)
                        {
                            if(trade.PositionModify(ticket, currentSL, newTP))
                            {
                                Print("长周期趋势有利, 扩大止盈: ", newTP);
                            }
                        }
                    }
                    else
                    {
                        newTP = NormalizeDouble(openPrice - newTPDistance, digits);
                        if(newTP < currentTP - 50 * point * 10)
                        {
                            if(trade.PositionModify(ticket, currentSL, newTP))
                            {
                                Print("长周期趋势有利, 扩大止盈: ", newTP);
                            }
                        }
                    }
                }
            }

            // 动态止损和移动止损
            if(InpDynamicSL && InpUseTrailingStop && infoIndex >= 0)
            {
                if(profit > positionInfos[infoIndex].highestProfit)
                {
                    positionInfos[infoIndex].highestProfit = profit;
                }

                if(profit >= InpMinProfitForTrailing && !positionInfos[infoIndex].trailingActivated)
                {
                    positionInfos[infoIndex].trailingActivated = true;
                }

                if(positionInfos[infoIndex].trailingActivated)
                {
                    double trailingStop = InpTrailingStopPoints;

                    if(posType == POSITION_TYPE_BUY)
                    {
                        double newSL = currentPrice - trailingStop * point * 10;
                        newSL = NormalizeDouble(newSL, digits);

                        if(newSL > currentSL && newSL > openPrice)
                        {
                            if(trade.PositionModify(ticket, newSL, currentTP))
                            {
                                Print("多单移动止损: ", newSL, ", 当前价格: ", currentPrice);
                            }
                        }
                    }
                    else if(posType == POSITION_TYPE_SELL)
                    {
                        double newSL = currentPrice + trailingStop * point * 10;
                        newSL = NormalizeDouble(newSL, digits);

                        if(newSL < currentSL && newSL < openPrice)
                        {
                            if(trade.PositionModify(ticket, newSL, currentTP))
                            {
                                Print("空单移动止损: ", newSL, ", 当前价格: ", currentPrice);
                            }
                        }
                    }
                }
            }
        }
    }
}
//+------------------------------------------------------------------+