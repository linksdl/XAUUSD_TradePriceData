//+------------------------------------------------------------------+
//|                                                    HuluEA_V51_Enhanced.mq5 |
//|                                          HuluEA葫芦智能交易系统   |
//|         V5.1 增强版 - 多周期趋势判断 (15分钟+30分钟+1小时)              |
//+------------------------------------------------------------------+
#property copyright "HuluEA Trading System V5.1 Enhanced"
#property link      ""
#property version   "5.12"
#property strict

#include <Trade\Trade.mqh>

//+------------------------------------------------------------------+
//| 输入参数                                                           |
//+------------------------------------------------------------------+
// 基础配置
input string InpSymbol = "XAUUSD";              // 交易品种
input int    InpMagicNumber = 20260408;         // MagicNumber
input string InpOrderComment = "HuluEA_V51_Enhanced";     // 订单注释

// 交易周期 - 全部基于5分钟
input ENUM_TIMEFRAMES InpTradeTimeframe = PERIOD_M5;  // 交易周期 (M5)

// ============ V5.1 增强版：多周期趋势判断参数 ============
input bool   InpUseMultiTimeframe = true;       // 启用多周期趋势判断
input double InpMTF_Weight_M5 = 0.30;           // M5周期权重
input double InpMTF_Weight_M15 = 0.30;          // M15周期权重
input double InpMTF_Weight_M30 = 0.20;          // M30周期权重
input double InpMTF_Weight_H1 = 0.20;           // H1周期权重

// ============ V5.1 增强版：15分钟周期技术指标 ============
input ENUM_TIMEFRAMES InpM15_RSITimeframe = PERIOD_M15;    // M15 RSI周期
input int    InpM15_RSIPeriod = 14;            // M15 RSI周期
input int    InpM15_RSIOverbought = 70;        // M15 RSI超买线
input int    InpM15_RSIOversold = 30;          // M15 RSI超卖线

input ENUM_TIMEFRAMES InpM15_MACDTimeframe = PERIOD_M15;   // M15 MACD周期
input int    InpM15_MACDFastPeriod = 12;       // M15 MACD快线周期
input int    InpM15_MACDSlowPeriod = 26;       // M15 MACD慢线周期
input int    InpM15_MACDSignalPeriod = 9;      // M15 MACD信号线周期

input ENUM_TIMEFRAMES InpM15_EMATimeframe = PERIOD_M15;    // M15 EMA周期
input int    InpM15_EMAPeriod = 50;            // M15 EMA周期

// ============ V5.1 增强版：30分钟周期技术指标 ============
input ENUM_TIMEFRAMES InpM30_RSITimeframe = PERIOD_M30;    // M30 RSI周期
input int    InpM30_RSIPeriod = 14;            // M30 RSI周期
input int    InpM30_RSIOverbought = 70;        // M30 RSI超买线
input int    InpM30_RSIOversold = 30;          // M30 RSI超卖线

input ENUM_TIMEFRAMES InpM30_MACDTimeframe = PERIOD_M30;   // M30 MACD周期
input int    InpM30_MACDFastPeriod = 12;       // M30 MACD快线周期
input int    InpM30_MACDSlowPeriod = 26;       // M30 MACD慢线周期
input int    InpM30_MACDSignalPeriod = 9;      // M30 MACD信号线周期

input ENUM_TIMEFRAMES InpM30_EMATimeframe = PERIOD_M30;    // M30 EMA周期
input int    InpM30_EMAPeriod = 50;            // M30 EMA周期

// ============ V5.1 增强版：1小时周期技术指标 ============
input ENUM_TIMEFRAMES InpH1_RSITimeframe = PERIOD_H1;      // H1 RSI周期
input int    InpH1_RSIPeriod = 14;             // H1 RSI周期
input int    InpH1_RSIOverbought = 70;         // H1 RSI超买线
input int    InpH1_RSIOversold = 30;           // H1 RSI超卖线

input ENUM_TIMEFRAMES InpH1_MACDTimeframe = PERIOD_H1;     // H1 MACD周期
input int    InpH1_MACDFastPeriod = 12;        // H1 MACD快线周期
input int    InpH1_MACDSlowPeriod = 26;        // H1 MACD慢线周期
input int    InpH1_MACDSignalPeriod = 9;       // H1 MACD信号线周期

input ENUM_TIMEFRAMES InpH1_EMATimeframe = PERIOD_H1;      // H1 EMA周期
input int    InpH1_EMAPeriod = 50;             // H1 EMA周期
input int    InpH1_EMA200Period = 200;         // H1 EMA200周期

// V5.0 动态手数管理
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

// 技术指标 - 全部基于5分钟周期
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

// ATR指标
input ENUM_TIMEFRAMES InpATR_Timeframe = PERIOD_M5;      // ATR周期
input int    InpATR_Period = 14;                // ATR周期

// 交易时间设置 - 全天24小时
input int    InpTradeStartHour = 0;            // 交易开始小时 (UTC) - 全天交易
input int    InpTradeEndHour = 24;             // 交易结束小时 (UTC) - 全天交易

// 风险管理 - V5.1盈亏因子优化版
input int    InpStopLossPoints = 350;          // 止损点数 (优化: 400->350)
input int    InpTakeProfitPoints = 1200;       // 止盈点数 (优化: 1000->1200)
input bool   InpUseATR = true;                 // 使用ATR动态止损
input double InpATR_Multiplier = 1.5;          // ATR止损倍数 (优化: 2.0->1.5)
input double InpATR_TP_Multiplier = 3.5;       // ATR止盈倍数 (优化: 3.0->3.5)
input bool   InpDynamicSL = true;              // 启用动态止损
input bool   InpUseTrailingStop = true;        // 启用移动止损
input int    InpTrailingStopPoints = 350;      // 移动止损距离 (优化: 400->350)
input int    InpMinProfitForTrailing = 800;    // 移动止损触发点 (优化: 500->800)

// 入场过滤条件
input double InpMinBBWidth = 0.015;             // 最小布林带宽度
input int    InpConsecutiveLosses = 4;         // 连续亏损后停止交易

// 每日交易频率控制
input int    InpMaxTradesPerDay = 10;           // 每天最大交易次数
input int    InpMinTradesPerDay = 1;            // 每天最小交易次数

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

// 30分钟指标句柄
int m30_rsiHandle;
int m30_macdHandle;
int m30_emaHandle;

// 1小时指标句柄
int h1_rsiHandle;
int h1_macdHandle;
int h1_emaHandle;
int h1_ema200Handle;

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

// 30分钟指标值
double m30_rsiValue[];
double m30_macdMain[];
double m30_macdSignal[];
double m30_macdHistogram[];
double m30_emaValue[];

// 1小时指标值
double h1_rsiValue[];
double h1_macdMain[];
double h1_macdSignal[];
double h1_macdHistogram[];
double h1_emaValue[];
double h1_ema200Value[];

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

// 多周期趋势结构
struct MultiTimeframeTrend {
    double upScore;      // 上涨得分 (0-100)
    double downScore;    // 下跌得分 (0-100)
    double rangeScore;   // 震荡得分 (0-100)
};

MultiTimeframeTrend currentMTFTrend;
datetime lastMTFCheck = 0;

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

// 持仓跟踪 - V5.1简化版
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

    // 初始化多周期指标句柄
    if(InpUseMultiTimeframe)
    {
        // 15分钟
        m15_rsiHandle = iRSI(InpSymbol, InpM15_RSITimeframe, InpM15_RSIPeriod, PRICE_CLOSE);
        m15_macdHandle = iMACD(InpSymbol, InpM15_MACDTimeframe, InpM15_MACDFastPeriod,
                               InpM15_MACDSlowPeriod, InpM15_MACDSignalPeriod, PRICE_CLOSE);
        m15_emaHandle = iMA(InpSymbol, InpM15_EMATimeframe, InpM15_EMAPeriod, 0, MODE_EMA, PRICE_CLOSE);

        // 30分钟
        m30_rsiHandle = iRSI(InpSymbol, InpM30_RSITimeframe, InpM30_RSIPeriod, PRICE_CLOSE);
        m30_macdHandle = iMACD(InpSymbol, InpM30_MACDTimeframe, InpM30_MACDFastPeriod,
                               InpM30_MACDSlowPeriod, InpM30_MACDSignalPeriod, PRICE_CLOSE);
        m30_emaHandle = iMA(InpSymbol, InpM30_EMATimeframe, InpM30_EMAPeriod, 0, MODE_EMA, PRICE_CLOSE);

        // 1小时
        h1_rsiHandle = iRSI(InpSymbol, InpH1_RSITimeframe, InpH1_RSIPeriod, PRICE_CLOSE);
        h1_macdHandle = iMACD(InpSymbol, InpH1_MACDTimeframe, InpH1_MACDFastPeriod,
                              InpH1_MACDSlowPeriod, InpH1_MACDSignalPeriod, PRICE_CLOSE);
        h1_emaHandle = iMA(InpSymbol, InpH1_EMATimeframe, InpH1_EMAPeriod, 0, MODE_EMA, PRICE_CLOSE);
        h1_ema200Handle = iMA(InpSymbol, InpH1_EMATimeframe, InpH1_EMA200Period, 0, MODE_EMA, PRICE_CLOSE);
    }

    // 检查指标句柄有效性
    bool handlesValid = true;
    if(rsiHandle == INVALID_HANDLE || macdHandle == INVALID_HANDLE ||
       kdjHandle == INVALID_HANDLE || bbHandle == INVALID_HANDLE ||
       atrHandle == INVALID_HANDLE)
    {
        handlesValid = false;
    }

    if(InpUseMultiTimeframe)
    {
        if(m15_rsiHandle == INVALID_HANDLE || m15_macdHandle == INVALID_HANDLE ||
           m15_emaHandle == INVALID_HANDLE ||
           m30_rsiHandle == INVALID_HANDLE || m30_macdHandle == INVALID_HANDLE ||
           m30_emaHandle == INVALID_HANDLE ||
           h1_rsiHandle == INVALID_HANDLE || h1_macdHandle == INVALID_HANDLE ||
           h1_emaHandle == INVALID_HANDLE || h1_ema200Handle == INVALID_HANDLE)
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

    // 设置数组 - 多周期
    if(InpUseMultiTimeframe)
    {
        ArraySetAsSeries(m15_rsiValue, true);
        ArraySetAsSeries(m15_macdMain, true);
        ArraySetAsSeries(m15_macdSignal, true);
        ArraySetAsSeries(m15_macdHistogram, true);
        ArraySetAsSeries(m15_emaValue, true);

        ArraySetAsSeries(m30_rsiValue, true);
        ArraySetAsSeries(m30_macdMain, true);
        ArraySetAsSeries(m30_macdSignal, true);
        ArraySetAsSeries(m30_macdHistogram, true);
        ArraySetAsSeries(m30_emaValue, true);

        ArraySetAsSeries(h1_rsiValue, true);
        ArraySetAsSeries(h1_macdMain, true);
        ArraySetAsSeries(h1_macdSignal, true);
        ArraySetAsSeries(h1_macdHistogram, true);
        ArraySetAsSeries(h1_emaValue, true);
        ArraySetAsSeries(h1_ema200Value, true);
    }

    // 初始化每日权益
    dailyEquity = AccountInfoDouble(ACCOUNT_EQUITY);
    dailyHighEquity = dailyEquity;
    dailyLowEquity = dailyEquity;

    // 初始化持仓信息数组
    ArrayResize(positionInfos, 0);

    // 初始化多周期趋势
    currentMTFTrend.upScore = 0;
    currentMTFTrend.downScore = 0;
    currentMTFTrend.rangeScore = 0;

    // 获取当前日期
    MqlDateTime dt;
    TimeCurrent(dt);
    currentDay = StringToTime(StringFormat(dt.year, "-", dt.mon, "-", dt.day));

    Print("HuluEA V5.1 Enhanced 初始化成功! Symbol: ", InpSymbol, ", Magic: ", InpMagicNumber);
    Print("特性: 动态手数管理 (0.01-0.10), 24小时全天交易");
    Print("V5.1 Enhanced新增: 多周期趋势判断 (M5+M15+M30+H1) 提高市场类型判断准确性");
    if(InpUseMultiTimeframe)
    {
        Print("多周期权重: M5=", InpMTF_Weight_M5, " M15=", InpMTF_Weight_M15, " M30=", InpMTF_Weight_M30, " H1=", InpMTF_Weight_H1);
    }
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

    // 释放多周期指标句柄
    if(InpUseMultiTimeframe)
    {
        IndicatorRelease(m15_rsiHandle);
        IndicatorRelease(m15_macdHandle);
        IndicatorRelease(m15_emaHandle);

        IndicatorRelease(m30_rsiHandle);
        IndicatorRelease(m30_macdHandle);
        IndicatorRelease(m30_emaHandle);

        IndicatorRelease(h1_rsiHandle);
        IndicatorRelease(h1_macdHandle);
        IndicatorRelease(h1_emaHandle);
        IndicatorRelease(h1_ema200Handle);
    }

    ArrayResize(positionInfos, 0);
    Print("HuluEA V5.1 Enhanced 已卸载");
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

    // V5.1 Enhanced新增：更新多周期趋势
    if(InpUseMultiTimeframe && TimeCurrent() - lastMTFCheck > PeriodSeconds(PERIOD_M15))
    {
        UpdateMultiTimeframeTrend();
        lastMTFCheck = TimeCurrent();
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
        consecutiveLosses = 0;  // 新的一天重置连续亏损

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

    // 全天24小时交易
    return (hour >= InpTradeStartHour && hour < InpTradeEndHour);
}

//+------------------------------------------------------------------+
//| 更新指标数据 - 5分钟+多周期                                         |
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

    // 更新多周期指标
    if(InpUseMultiTimeframe)
    {
        // 15分钟
        if(CopyBuffer(m15_rsiHandle, 0, 0, 3, m15_rsiValue) < 3) return false;
        if(CopyBuffer(m15_macdHandle, 0, 0, 3, m15_macdMain) < 3) return false;
        if(CopyBuffer(m15_macdHandle, 1, 0, 3, m15_macdSignal) < 3) return false;
        if(CopyBuffer(m15_emaHandle, 0, 0, 3, m15_emaValue) < 3) return false;

        for(int i = 0; i < 3; i++)
        {
            m15_macdHistogram[i] = m15_macdMain[i] - m15_macdSignal[i];
        }

        // 30分钟
        if(CopyBuffer(m30_rsiHandle, 0, 0, 3, m30_rsiValue) < 3) return false;
        if(CopyBuffer(m30_macdHandle, 0, 0, 3, m30_macdMain) < 3) return false;
        if(CopyBuffer(m30_macdHandle, 1, 0, 3, m30_macdSignal) < 3) return false;
        if(CopyBuffer(m30_emaHandle, 0, 0, 3, m30_emaValue) < 3) return false;

        for(int i = 0; i < 3; i++)
        {
            m30_macdHistogram[i] = m30_macdMain[i] - m30_macdSignal[i];
        }

        // 1小时
        if(CopyBuffer(h1_rsiHandle, 0, 0, 3, h1_rsiValue) < 3) return false;
        if(CopyBuffer(h1_macdHandle, 0, 0, 3, h1_macdMain) < 3) return false;
        if(CopyBuffer(h1_macdHandle, 1, 0, 3, h1_macdSignal) < 3) return false;
        if(CopyBuffer(h1_emaHandle, 0, 0, 3, h1_emaValue) < 3) return false;
        if(CopyBuffer(h1_ema200Handle, 0, 0, 3, h1_ema200Value) < 3) return false;

        for(int i = 0; i < 3; i++)
        {
            h1_macdHistogram[i] = h1_macdMain[i] - h1_macdSignal[i];
        }
    }

    return true;
}

//+------------------------------------------------------------------+
//| V5.1 Enhanced新增：计算单个周期的趋势得分                            |
//+------------------------------------------------------------------+
void CalculateTrendScore(double rsi, double macdMain, double macdSignal,
                         double macdHist, double prevMacdHist, double ema,
                         double ema200, double price, bool useEMA200,
                         double &upScore, double &downScore, double &rangeScore)
{
    upScore = 0;
    downScore = 0;
    rangeScore = 0;

    // RSI得分
    if(rsi > 60)
        upScore += 15;
    else if(rsi > 50)
        upScore += 5;
    else if(rsi < 40)
        downScore += 15;
    else if(rsi < 50)
        downScore += 5;
    else
        rangeScore += 10;

    // MACD得分
    if(macdMain > 0 && macdMain > macdSignal)
        upScore += 20;
    else if(macdMain > 0)
        upScore += 5;
    else if(macdMain < 0 && macdMain < macdSignal)
        downScore += 20;
    else if(macdMain < 0)
        downScore += 5;
    else
        rangeScore += 10;

    // MACD柱状图趋势
    if(macdHist > prevMacdHist && macdHist > 0)
        upScore += 15;
    else if(macdHist < prevMacdHist && macdHist < 0)
        downScore += 15;
    else
        rangeScore += 5;

    // EMA趋势
    if(ema > 0 && price > ema)
        upScore += 20;
    else if(ema > 0 && price < ema)
        downScore += 20;
    else
        rangeScore += 10;

    // EMA200长周期趋势
    if(useEMA200 && ema200 > 0)
    {
        if(price > ema200)
            upScore += 30;
        else
            downScore += 30;
    }
}

//+------------------------------------------------------------------+
//| V5.1 Enhanced新增：更新多周期趋势                                    |
//+------------------------------------------------------------------+
void UpdateMultiTimeframeTrend()
{
    if(!InpUseMultiTimeframe) return;

    double price = SymbolInfoDouble(InpSymbol, SYMBOL_BID);

    // M5趋势
    double m5Up, m5Down, m5Range;
    CalculateTrendScore(rsiValue[0], macdMain[0], macdSignal[0],
                        macdHistogram[0], macdHistogram[1], bbMiddle[0],
                        0, price, false, m5Up, m5Down, m5Range);

    // M15趋势
    double m15Up, m15Down, m15Range;
    CalculateTrendScore(m15_rsiValue[0], m15_macdMain[0], m15_macdSignal[0],
                        m15_macdHistogram[0], m15_macdHistogram[1], m15_emaValue[0],
                        0, price, false, m15Up, m15Down, m15Range);

    // M30趋势
    double m30Up, m30Down, m30Range;
    CalculateTrendScore(m30_rsiValue[0], m30_macdMain[0], m30_macdSignal[0],
                        m30_macdHistogram[0], m30_macdHistogram[1], m30_emaValue[0],
                        0, price, false, m30Up, m30Down, m30Range);

    // H1趋势
    double h1Up, h1Down, h1Range;
    CalculateTrendScore(h1_rsiValue[0], h1_macdMain[0], h1_macdSignal[0],
                        h1_macdHistogram[0], h1_macdHistogram[1], h1_emaValue[0],
                        h1_ema200Value[0], price, true, h1Up, h1Down, h1Range);

    // 计算加权平均
    currentMTFTrend.upScore = m5Up * InpMTF_Weight_M5 + m15Up * InpMTF_Weight_M15 +
                              m30Up * InpMTF_Weight_M30 + h1Up * InpMTF_Weight_H1;
    currentMTFTrend.downScore = m5Down * InpMTF_Weight_M5 + m15Down * InpMTF_Weight_M15 +
                                m30Down * InpMTF_Weight_M30 + h1Down * InpMTF_Weight_H1;
    currentMTFTrend.rangeScore = m5Range * InpMTF_Weight_M5 + m15Range * InpMTF_Weight_M15 +
                                 m30Range * InpMTF_Weight_M30 + h1Range * InpMTF_Weight_H1;

    // 输出多周期趋势信息（每30分钟）
    static datetime lastMTFPrint = 0;
    if(TimeCurrent() - lastMTFPrint > 1800)
    {
        Print("=== 多周期趋势分析 ===");
        Print("上涨得分: ", DoubleToString(currentMTFTrend.upScore, 1));
        Print("下跌得分: ", DoubleToString(currentMTFTrend.downScore, 1));
        Print("震荡得分: ", DoubleToString(currentMTFTrend.rangeScore, 1));
        lastMTFPrint = TimeCurrent();
    }
}

//+------------------------------------------------------------------+
//| 判断市场类型 (V5.1 Enhanced - 多周期增强)                           |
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

    // 布林带宽度
    double bbWidth = (currBBUpper - currBBLower) / currBBMiddle;

    // RSI中位
    bool rsiMidRange = (currRSI > 40 && currRSI < 60);

    // MACD趋势
    bool macdUp = (currMACD > currMACDSignal && currMACD > 0);
    bool macdDown = (currMACD < currMACDSignal && currMACD < 0);

    // MACD柱状图趋势
    bool histGrowingUp = (currMACDHist > prevMACDHist && currMACDHist > 0);
    bool histGrowingDown = (currMACDHist < prevMACDHist && currMACDHist < 0);

    // KDJ金叉死叉
    bool kdjGoldenCross = (prevKDJ_K <= prevKDJ_D && currKDJ_K > currKDJ_D);
    bool kdjDeathCross = (prevKDJ_K >= prevKDJ_D && currKDJ_K < currKDJ_D);

    // 获取价格
    double bid = SymbolInfoDouble(InpSymbol, SYMBOL_BID);
    double ask = SymbolInfoDouble(InpSymbol, SYMBOL_ASK);

    // V5.1 Enhanced新增：多周期趋势辅助判断
    double upTrend = InpUseMultiTimeframe ? currentMTFTrend.upScore : 0;
    double downTrend = InpUseMultiTimeframe ? currentMTFTrend.downScore : 0;
    double rangeTrend = InpUseMultiTimeframe ? currentMTFTrend.rangeScore : 0;

    // 突破判断
    bool breakOutUp = (ask > currBBUpper);
    bool breakOutDown = (bid < currBBLower);

    // ========== 单边上涨判断 ==========
    // V5.1 Enhanced增强：使用多周期趋势确认
    bool strongUpTrend = (upTrend > downTrend && upTrend > rangeTrend && upTrend > 40);

    if(currRSI > 50 && macdUp && currKDJ_K > currKDJ_D && bbWidth > InpMinBBWidth)
    {
        // V5.1 Enhanced新增：多周期确认
        if(!InpUseMultiTimeframe || strongUpTrend)
            return MARKET_SINGLE_UP;
    }

    // ========== 单边下跌判断 ==========
    bool strongDownTrend = (downTrend > upTrend && downTrend > rangeTrend && downTrend > 40);

    if(currRSI < 50 && macdDown && currKDJ_K < currKDJ_D && bbWidth > InpMinBBWidth)
    {
        // V5.1 Enhanced新增：多周期确认
        if(!InpUseMultiTimeframe || strongDownTrend)
            return MARKET_SINGLE_DOWN;
    }

    // ========== 箱体震荡判断 ==========
    bool strongRange = (rangeTrend > upTrend && rangeTrend > downTrend && rangeTrend > 30);

    if(rsiMidRange && abs(currMACD) < 2 && bbWidth < 0.02)
    {
        // V5.1 Enhanced新增：多周期确认
        if(!InpUseMultiTimeframe || strongRange)
            return MARKET_BOX_RANGE;
    }

    // ========== 震荡上涨判断 ==========
    // V5.1 Enhanced新增：多周期震荡+轻微上涨
    bool rangeUp = (rangeTrend > upTrend && upTrend > 20);

    if(currRSI > 45 && currRSI < 65 && currMACD > 0)
    {
        if(!InpUseMultiTimeframe || rangeUp)
            return MARKET_RANGE_UP;
    }

    // ========== 震荡下跌判断 ==========
    // V5.1 Enhanced新增：多周期震荡+轻微下跌
    bool rangeDown = (rangeTrend > downTrend && downTrend > 20);

    if(currRSI > 35 && currRSI < 55 && currMACD < 0)
    {
        if(!InpUseMultiTimeframe || rangeDown)
            return MARKET_RANGE_DOWN;
    }

    // ========== 向上突破判断 ==========
    // V5.1 Enhanced新增：多周期突破确认
    bool breakUpConfirmed = (upTrend > 50 && currMACD > currMACDSignal);

    if(breakOutUp && macdUp && currRSI > 45)
    {
        if(!InpUseMultiTimeframe || breakUpConfirmed)
            return MARKET_BREAKOUT_UP;
    }

    // ========== 向下突破判断 ==========
    bool breakDownConfirmed = (downTrend > 50 && currMACD < currMACDSignal);

    if(breakOutDown && macdDown && currRSI < 55)
    {
        if(!InpUseMultiTimeframe || breakDownConfirmed)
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
//| V5.0 动态计算交易手数                                                  |
//+------------------------------------------------------------------+
double CalculateDynamicLotSize()
{
    double accountBalance = AccountInfoDouble(ACCOUNT_BALANCE);

    // 基于本金分段计算手数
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
        // 线性增长 0.05 - 0.10
        double ratio = (accountBalance - InpBalanceThreshold4) / (InpBalanceThreshold5 - InpBalanceThreshold4);
        lotSize = 0.05 + ratio * 0.05;
    }
    else
        lotSize = InpMaxLot;

    // 基于风险调整手数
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

    // 标准化手数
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
//| 计算动态止损止盈 (V5.1优化版)                                       |
//+------------------------------------------------------------------+
void CalculateDynamicSLTP(bool isBuy, double entryPrice, double &sl, double &tp)
{
    double point = SymbolInfoDouble(InpSymbol, SYMBOL_POINT);
    int digits = SymbolInfoInteger(InpSymbol, SYMBOL_DIGITS);

    double stopLossDistance = InpStopLossPoints * point * 10;
    double takeProfitDistance = InpTakeProfitPoints * point * 10;

    // 使用ATR动态调整 - 优化盈亏比到3.5:1
    if(InpUseATR && ArraySize(atrValue) > 0)
    {
        stopLossDistance = atrValue[0] * InpATR_Multiplier;
        takeProfitDistance = atrValue[0] * InpATR_TP_Multiplier;  // 3.5:1盈亏比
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
//| 执行交易逻辑 (V5.0优化版 - 保持原有逻辑)                             |
//+------------------------------------------------------------------+
void ExecuteTradeLogic()
{
    int currentOrders = GetCurrentOrderCount();

    if(currentOrders >= InpMaxOrders || tradingHalted)
    {
        return;
    }

    // 检查每日交易频率
    if(dailyTradeCount >= InpMaxTradesPerDay)
    {
        return;
    }

    // 最小交易间隔 (25分钟)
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
            // 单边上涨: 趋势确认
            if(macdHistogram[1] < 0 && macdHistogram[0] > 0 &&
               rsiValue[1] < 40 && rsiValue[0] > 40 && rsiValue[0] < 65 &&
               kdjK[1] < kdjD[1] && kdjK[0] > kdjD[0])
            {
                CalculateDynamicSLTP(true, ask, sl, tp);
                OpenBuy(lotSize, sl, tp);
            }
            break;

        case MARKET_SINGLE_DOWN:
            // 单边下跌: 趋势确认
            if(macdHistogram[1] > 0 && macdHistogram[0] < 0 &&
               rsiValue[1] > 60 && rsiValue[0] < 60 && rsiValue[0] > 35 &&
               kdjK[1] > kdjD[1] && kdjK[0] < kdjD[0])
            {
                CalculateDynamicSLTP(false, bid, sl, tp);
                OpenSell(lotSize, sl, tp);
            }
            break;

        case MARKET_BOX_RANGE:
            // 箱体震荡: 布林带边界交易
            if(ask < bbLower[0] && rsiValue[0] < 35 && kdjK[0] < kdjD[0])
            {
                CalculateDynamicSLTP(true, ask, sl, tp);
                OpenBuy(lotSize, sl, tp);
            }
            else if(bid > bbUpper[0] && rsiValue[0] > 65 && kdjK[0] > kdjD[0])
            {
                CalculateDynamicSLTP(false, bid, sl, tp);
                OpenSell(lotSize, sl, tp);
            }
            break;

        case MARKET_RANGE_UP:
            // 震荡上涨: 回调买入
            if(ask < bbMiddle[0] && macdMain[0] > 0 && rsiValue[0] > 35)
            {
                CalculateDynamicSLTP(true, ask, sl, tp);
                OpenBuy(lotSize, sl, tp);
            }
            break;

        case MARKET_RANGE_DOWN:
            // 震荡下跌: 反弹卖出
            if(bid > bbMiddle[0] && macdMain[0] < 0 && rsiValue[0] < 65)
            {
                CalculateDynamicSLTP(false, bid, sl, tp);
                OpenSell(lotSize, sl, tp);
            }
            break;

        case MARKET_BREAKOUT_UP:
            // 向上突破: 确认后做多
            if(ask > bbUpper[0] && macdMain[0] > macdSignal[0] && rsiValue[0] > 45)
            {
                CalculateDynamicSLTP(true, ask, sl, tp);
                OpenBuy(lotSize, sl, tp);
            }
            break;

        case MARKET_BREAKOUT_DOWN:
            // 向下突破: 确认后做空
            if(bid < bbLower[0] && macdMain[0] < macdSignal[0] && rsiValue[0] < 55)
            {
                CalculateDynamicSLTP(false, bid, sl, tp);
                OpenSell(lotSize, sl, tp);
            }
            break;

        default:
            break;
    }
}

//+------------------------------------------------------------------+
//| 开多单 (V5.1优化版)                                                 |
//+------------------------------------------------------------------+
void OpenBuy(double lotSize, double sl, double tp)
{
    double ask = SymbolInfoDouble(InpSymbol, SYMBOL_ASK);
    int digits = SymbolInfoInteger(InpSymbol, SYMBOL_DIGITS);

    sl = NormalizeDouble(sl, digits);
    tp = NormalizeDouble(tp, digits);

    if(trade.Buy(lotSize, InpSymbol, ask, sl, tp, InpOrderComment))
    {
        lastTradeTime = TimeCurrent();
        dailyTradeCount++;
        ulong ticket = trade.ResultOrder();
        int barIndex = iBarShift(InpSymbol, PERIOD_M5);

        PositionInfo info;
        info.entryPrice = ask;
        info.highestProfit = 0;
        info.trailingActivated = false;
        info.entryIndex = barIndex;
        int idx = ArraySize(positionInfos);
        ArrayResize(positionInfos, idx + 1);
        positionInfos[idx] = info;

        Print("多单开仓成功! 价格: ", ask, " 手数: ", lotSize, " 止损: ", sl, " 止盈: ", tp);

        // V5.1 Enhanced新增：输出多周期趋势信息
        if(InpUseMultiTimeframe)
        {
            Print("多周期趋势: 上涨=", DoubleToString(currentMTFTrend.upScore, 1),
                  " 下跌=", DoubleToString(currentMTFTrend.downScore, 1),
                  " 震荡=", DoubleToString(currentMTFTrend.rangeScore, 1));
        }
    }
    else
    {
        Print("多单开仓失败! 错误: ", GetLastError());
    }
}

//+------------------------------------------------------------------+
//| 开空单 (V5.1优化版)                                                 |
//+------------------------------------------------------------------+
void OpenSell(double lotSize, double sl, double tp)
{
    double bid = SymbolInfoDouble(InpSymbol, SYMBOL_BID);
    int digits = SymbolInfoInteger(InpSymbol, SYMBOL_DIGITS);

    sl = NormalizeDouble(sl, digits);
    tp = NormalizeDouble(tp, digits);

    if(trade.Sell(lotSize, InpSymbol, bid, sl, tp, InpOrderComment))
    {
        lastTradeTime = TimeCurrent();
        dailyTradeCount++;
        ulong ticket = trade.ResultOrder();
        int barIndex = iBarShift(InpSymbol, PERIOD_M5);

        PositionInfo info;
        info.entryPrice = bid;
        info.highestProfit = 0;
        info.trailingActivated = false;
        info.entryIndex = barIndex;
        int idx = ArraySize(positionInfos);
        ArrayResize(positionInfos, idx + 1);
        positionInfos[idx] = info;

        Print("空单开仓成功! 价格: ", bid, " 手数: ", lotSize, " 止损: ", sl, " 止盈: ", tp);

        // V5.1 Enhanced新增：输出多周期趋势信息
        if(InpUseMultiTimeframe)
        {
            Print("多周期趋势: 上涨=", DoubleToString(currentMTFTrend.upScore, 1),
                  " 下跌=", DoubleToString(currentMTFTrend.downScore, 1),
                  " 震荡=", DoubleToString(currentMTFTrend.rangeScore, 1));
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
//| 管理现有持仓 (V5.1优化版 - 保持原有逻辑)                            |
//+------------------------------------------------------------------+
void ManagePositions()
{
    for(int i = PositionsTotal() - 1; i >= 0; i--)
    {
        if(PositionSelectByTicket(PositionGetTicket(i)))
        {
            if(PositionGetInteger(POSITION_MAGIC) != InpMagicNumber ||
               PositionGetString(POSITION_SYMBOL) != InpSymbol);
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

            // 计算当前盈亏 (点数)
            double profit = 0;
            double profitPercent = 0;  // 盈亏百分比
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

            // 检查平仓 (止盈或止损)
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

            // 动态止损和移动止损
            if(InpDynamicSL && InpUseTrailingStop && infoIndex >= 0)
            {
                // 更新最高盈利
                if(profit > positionInfos[infoIndex].highestProfit)
                {
                    positionInfos[infoIndex].highestProfit = profit;
                }

                // 激活移动止损
                if(profit >= InpMinProfitForTrailing && !positionInfos[infoIndex].trailingActivated)
                {
                    positionInfos[infoIndex].trailingActivated = true;
                }

                // 执行移动止损
                if(positionInfos[infoIndex].trailingActivated)
                {
                    double trailingStop = InpTrailingStopPoints;

                    if(posType == POSITION_TYPE_BUY)
                    {
                        double newSL = currentPrice - trailingStop * point * 10;
                        newSL = NormalizeDouble(newSL, digits);

                        // 新止损必须优于当前止损且不能低于开仓价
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

                        // 新止损必须优于当前止损且不能高于开仓价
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