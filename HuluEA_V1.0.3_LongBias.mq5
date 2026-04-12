//+------------------------------------------------------------------+
//|                                     HuluEA_V1.0.3_LongBias.mq5 |
//|                                          HuluEA葫芦智能交易系统   |
//|         V1.0.3_LongBias 做多偏好版 - 做多信号权重 > 做空信号权重                     |
//+------------------------------------------------------------------+
#property copyright "HuluEA Trading System V1.0.3_LongBias"
#property link      ""
#property version   "1.03"
#property strict

#include <Trade\Trade.mqh>

//+------------------------------------------------------------------+
//| 输入参数                                                           |
//+------------------------------------------------------------------+
// 基础配置
input string InpSymbol = "XAUUSDm";              // 交易品种
input int    InpMagicNumber = 20260409;         // MagicNumber
input string InpOrderComment = "HuluEA_V1.03_Long_Bias";        // 订单注释

// 交易周期 - 全部基于5分钟
input ENUM_TIMEFRAMES InpTradeTimeframe = PERIOD_M5;  // 交易周期 (M5)

// ============ V1.03_LongBias增强版：多周期趋势判断参数 ============
input bool   InpUseMultiTimeframe = false;       // 启用多周期趋势判断
// V1.03_LongBias优化：做多信号权重 > 做空信号权重
input double InpMTF_Weight_M5 = 0.55;           // M5周期权重 (增加)
input double InpMTF_Weight_M15 = 0.30;          // M15周期权重
input double InpMTF_Weight_M30 = 0.10;          // M30周期权重
input double InpMTF_Weight_H1 = 0.05;           // H1周期权重

// V1.03_LongBias新增：做多偏好系数
input double InpLongBiasCoefficient = 1.2;      // 做多信号增强系数 (1.0-3.0)
input double InpShortBiasCoefficient = 0.9;     // 做空信号减弱系数 (0.1-1.0)

// V1.03_LongBias新增：多周期趋势调整
input int    InpMTF_UpTrendThreshold = 30;      // 上涨趋势阈值 (降低，更容易确认)
input int    InpMTF_DownTrendThreshold = 50;    // 下跌趋势阈值 (提高，更难确认)

// ============ V1.03_LongBias增强版：15分钟周期技术指标 ============
input ENUM_TIMEFRAMES InpM15_RSITimeframe = PERIOD_M15;    // M15 RSI周期
input int    InpM15_RSIPeriod = 14;            // M15 RSI周期
input int    InpM15_RSIOverbought = 80;        // M15 RSI超买线
input int    InpM15_RSIOversold = 20;          // M15 RSI超卖线

input ENUM_TIMEFRAMES InpM15_MACDTimeframe = PERIOD_M15;   // M15 MACD周期
input int    InpM15_MACDFastPeriod = 12;       // M15 MACD快线周期
input int    InpM15_MACDSlowPeriod = 26;       // M15 MACD慢线周期
input int    InpM15_MACDSignalPeriod = 9;      // M15 MACD信号线周期

input ENUM_TIMEFRAMES InpM15_EMATimeframe = PERIOD_M15;    // M15 EMA周期
input int    InpM15_EMAPeriod = 50;            // M15 EMA周期

// ============ V1.03_LongBias增强版：30分钟周期技术指标 ============
input ENUM_TIMEFRAMES InpM30_RSITimeframe = PERIOD_M30;    // M30 RSI周期
input int    InpM30_RSIPeriod = 14;            // M30 RSI周期
input int    InpM30_RSIOverbought = 80;        // M30 RSI超买线
input int    InpM30_RSIOversold = 20;          // M30 RSI超卖线

input ENUM_TIMEFRAMES InpM30_MACDTimeframe = PERIOD_M30;   // M30 MACD周期
input int    InpM30_MACDFastPeriod = 12;       // M30 MACD快线周期
input int    InpM30_MACDSlowPeriod = 26;       // M30 MACD慢线周期
input int    InpM30_MACDSignalPeriod = 9;      // M30 MACD信号线周期

input ENUM_TIMEFRAMES InpM30_EMATimeframe = PERIOD_M30;    // M30 EMA周期
input int    InpM30_EMAPeriod = 50;            // M30 EMA周期

// ============ V1.03_LongBias增强版：1小时周期技术指标 ============
input ENUM_TIMEFRAMES InpH1_RSITimeframe = PERIOD_H1;      // H1 RSI周期
input int    InpH1_RSIPeriod = 14;             // H1 RSI周期
input int    InpH1_RSIOverbought = 75;         // H1 RSI超买线
input int    InpH1_RSIOversold = 25;           // H1 RSI超卖线

input ENUM_TIMEFRAMES InpH1_MACDTimeframe = PERIOD_H1;     // H1 MACD周期
input int    InpH1_MACDFastPeriod = 12;        // H1 MACD快线周期
input int    InpH1_MACDSlowPeriod = 26;        // H1 MACD慢线周期
input int    InpH1_MACDSignalPeriod = 9;       // H1 MACD信号线周期

input ENUM_TIMEFRAMES InpH1_EMATimeframe = PERIOD_H1;      // H1 EMA周期
input int    InpH1_EMAPeriod = 50;             // H1 EMA周期
input int    InpH1_EMA200Period = 200;         // H1 EMA200周期

// V1.03_LongBias增强版 动态手数管理
input double InpMinLot = 0.01;                  // 最小交易手
input double InpMaxLot = 0.10;                  // 最大交易手
input int    InpMaxOrders = 3;                  // 最多同时持仓单数
input double InpMaxLossPercent = 0.1;           // 每单最大损失(资金百分比)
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
input int    InpRSI_Overbought = 75;           // RSI超买线
input int    InpRSI_Oversold = 25;             // RSI超卖线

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
input double InpBB_Deviation = 2;            // 布林带偏差

// ATR指标
input ENUM_TIMEFRAMES InpATR_Timeframe = PERIOD_M5;      // ATR周期
input int    InpATR_Period = 14;                // ATR周期

// 交易时间设置 - 全天24小时
input int    InpTradeStartHour = 0;            // 交易开始小时 (UTC) - 全天交易
input int    InpTradeEndHour = 24;             // 交易结束小时 (UTC) - 全天交易

// 风险管理 - V1.03_LongBias增强版，盈亏因子优化版
input int    InpStopLossPoints = 350;          // 止损点数 (优化: 400->350)
input int    InpTakeProfitPoints = 1200;       // 止盈点数 (优化: 1000->1200)
input bool   InpUseATR = true;                 // 使用ATR动态止损
input double InpATR_Multiplier = 1.5;          // ATR止损倍数 (优化: 2.0->1.5)
input double InpATR_TP_Multiplier = 3.5;       // ATR止盈倍数 (优化: 3.0->3.5)
input bool   InpDynamicSL = true;              // 启用动态止损
input bool   InpUseTrailingStop = true;        // 启用移动止损
input int    InpTrailingStopPoints = 250;      // 移动止损距离 (优化: 400->350)
input int    InpMinProfitForTrailing = 500;    // 移动止损触发点 (优化: 500->800)

// 入场过滤条件
input double InpMinBBWidth = 0.005;            // V1.03_LongBias：降低布林带宽度要求 (0.015->0.005)
input int    InpConsecutiveLosses = 3;         // 连续亏损后停止交易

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
double dailyStartBalance = 0;  // V1.03_LongBias：记录当天初始余额
int consecutiveLosses = 0;
datetime lastTradeTime = 0;
bool tradingHalted = false;

// 每日交易统计
int dailyTradeCount = 0;
datetime currentDay = 0;

// V1.03_LongBias增强版：交易统计全局变量
int totalWins = 0;
int totalLosses = 0;
int totalTradesCount = 0;

// 持仓跟踪 - V1.03_LongBias增强版，简化版
struct PositionInfo {
    double entryPrice;
    double highestProfit;
    bool trailingActivated;
    int entryIndex;
};
PositionInfo positionInfos[];

// ============ V1.03_LongBias，新增：Display显示相关 ============
struct DisplayInfo {
    string version;
    string status;
    string marketType;
    string trendDirection;
    double currentPrice;
    double dailyProfit;
    double dailyProfitPercent;
    int totalTrades;
    int dailyTrades;
    int wins;
    int losses;
    double winRate;
    int consecutiveWins;
    int consecutiveLosses;
    int openPositions;
    double m5TrendScore;
    double m15TrendScore;
    double m30TrendScore;
    double h1TrendScore;
    datetime lastUpdateTime;
};

DisplayInfo displayInfo;

// Display面板标签
int displayPanelLabel;
int displayStatsLabel;
int displayTrendLabel;
int displayPositionsLabel;

// Display更新间隔（秒）
input int InpDisplayUpdateInterval = 1;  // Display更新间隔（秒）

// Display颜色配置
input color InpDisplayColorBullish = clrLime;       // 看涨颜色
input color InpDisplayColorBearish = clrRed;         // 看跌颜色
input color InpDisplayColorNeutral = clrYellow;      // 中性颜色
input color InpDisplayColorBackground = clrBlue;    // 背景颜色
input color InpDisplayColorText = clrWhite;          // 文本颜色

// ============ Display函数 ============

// 创建Display面板
void CreateDisplayPanel()
{
    // 创建主标题
    string title = "=== HuluEA V1.03_LongBias LongBias 做多偏好版 ===";
    int titleX = 30;
    int titleY = 20;

    ObjectCreate(0, "DisplayTitle", OBJ_LABEL, 0, 0, 0);
    ObjectSetString(0, "DisplayTitle", OBJPROP_TEXT, title);
    ObjectSetInteger(0, "DisplayTitle", OBJPROP_XDISTANCE, titleX);
    ObjectSetInteger(0, "DisplayTitle", OBJPROP_YDISTANCE, titleY);
    ObjectSetInteger(0, "DisplayTitle", OBJPROP_COLOR, InpDisplayColorText);
    ObjectSetInteger(0, "DisplayTitle", OBJPROP_FONTSIZE, 12);
    ObjectSetString(0, "DisplayTitle", OBJPROP_FONT, "Arial Bold");

    // 创建状态面板
    CreateDisplayLabel("DisplayStatus", "状态: 运行中", 20, 40);

    // 创建市场信息面板
    CreateDisplayLabel("DisplayMarket", "市场: 未知", 20, 60);

    // 创建趋势信息面板
    CreateDisplayLabel("DisplayTrend", "趋势: 中性", 20, 80);

    // 创建多周期趋势得分面板
    CreateDisplayLabel("DisplayMTF", "M5:0 | M15:0 | M30:0 | H1:0", 20, 100);

    // 创建价格信息面板
    CreateDisplayLabel("DisplayPrice", "价格: 0.00", 20, 120);

    // 创建今日盈亏面板
    CreateDisplayLabel("DisplayDailyPnL", "今日盈亏: $0.00 (0.00%)", 20, 140);

    // 创建交易统计面板
    CreateDisplayLabel("DisplayTrades", "总交易: 0 | 今日: 0", 20, 160);

    // 创建胜率面板
    CreateDisplayLabel("DisplayWinRate", "胜率: 0.0% (胜0/负0)", 20, 180);

    // 创建连续统计面板
    CreateDisplayLabel("DisplayStreak", "连胜: 0 | 连负: 0", 20, 200);

    // 创建持仓信息面板
    CreateDisplayLabel("DisplayPositions", "持仓: 0单", 20, 220);

    // 创建时间面板
    CreateDisplayLabel("DisplayTime", "更新时间: --", 20, 240);

    // V1.03_LongBias新增：做多偏好显示
    CreateDisplayLabel("DisplayBias", "做多偏好: 1.5x", 20, 260);

    Print("Display面板创建成功!");
}

// 创建Display标签
void CreateDisplayLabel(string name, string text, int x, int y)
{
    ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
    ObjectSetString(0, name, OBJPROP_TEXT, text);
    ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
    ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
    ObjectSetInteger(0, name, OBJPROP_COLOR, InpDisplayColorText);
    ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 9);
    ObjectSetString(0, name, OBJPROP_FONT, "Arial");
}

// 更新Display信息
void UpdateDisplay()
{
    datetime currentTime = TimeCurrent();

    // 每5秒更新一次
    if(currentTime - displayInfo.lastUpdateTime < InpDisplayUpdateInterval)
        return;

    displayInfo.lastUpdateTime = currentTime;

    // 更新价格
    double currentPrice = SymbolInfoDouble(InpSymbol, SYMBOL_BID);
    ObjectSetString(0, "DisplayPrice", OBJPROP_TEXT,
                   StringFormat("价格: %.2f", currentPrice));

    // 根据趋势设置颜色
    color trendColor = InpDisplayColorNeutral;
    if(displayInfo.m5TrendScore > 50 || displayInfo.m15TrendScore > 50 ||
       displayInfo.m30TrendScore > 50 || displayInfo.h1TrendScore > 50)
        trendColor = InpDisplayColorBullish;
    else if(displayInfo.m5TrendScore < -50 || displayInfo.m15TrendScore < -50 ||
            displayInfo.m30TrendScore < -50 || displayInfo.h1TrendScore < -50)
        trendColor = InpDisplayColorBearish;

    // 更新多周期趋势得分
    string mtfText = StringFormat("M5:%.0f | M15:%.0f | M30:%.0f | H1:%.0f",
                                  displayInfo.m5TrendScore,
                                  displayInfo.m15TrendScore,
                                  displayInfo.m30TrendScore,
                                  displayInfo.h1TrendScore);
    ObjectSetString(0, "DisplayMTF", OBJPROP_TEXT, mtfText);
    ObjectSetInteger(0, "DisplayMTF", OBJPROP_COLOR, trendColor);

    // 更新今日盈亏
    ObjectSetString(0, "DisplayDailyPnL", OBJPROP_TEXT,
                   StringFormat("今日盈亏: $%.2f (%.2f%%)",
                                  displayInfo.dailyProfit,
                                  displayInfo.dailyProfitPercent));

    // 设置盈亏颜色
    if(displayInfo.dailyProfit >= 0)
        ObjectSetInteger(0, "DisplayDailyPnL", OBJPROP_COLOR, InpDisplayColorBullish);
    else
        ObjectSetInteger(0, "DisplayDailyPnL", OBJPROP_COLOR, InpDisplayColorBearish);

    // 更新交易统计
    ObjectSetString(0, "DisplayTrades", OBJPROP_TEXT,
                   StringFormat("总交易: %d | 今日: %d",
                                  displayInfo.totalTrades,
                                  displayInfo.dailyTrades));

    // 更新胜率
    ObjectSetString(0, "DisplayWinRate", OBJPROP_TEXT,
                   StringFormat("胜率: %.1f%% (胜%d/负%d)",
                                  displayInfo.winRate,
                                  displayInfo.wins,
                                  displayInfo.losses));

    // 更新连续统计
    ObjectSetString(0, "DisplayStreak", OBJPROP_TEXT,
                   StringFormat("连胜: %d | 连负: %d",
                                  displayInfo.consecutiveWins,
                                  displayInfo.consecutiveLosses));

    // 更新持仓信息
    ObjectSetString(0, "DisplayPositions", OBJPROP_TEXT,
                   StringFormat("持仓: %d单", displayInfo.openPositions));

    // 更新时间
    MqlDateTime dt;
    TimeToStruct(currentTime, dt);
    ObjectSetString(0, "DisplayTime", OBJPROP_TEXT,
                   StringFormat("更新时间: %02d:%02d:%02d", dt.hour, dt.min, dt.sec));

    // 更新市场类型
    ObjectSetString(0, "DisplayMarket", OBJPROP_TEXT,
                   StringFormat("市场: %s", displayInfo.marketType));

    // 更新趋势方向
    ObjectSetString(0, "DisplayTrend", OBJPROP_TEXT,
                   StringFormat("趋势: %s", displayInfo.trendDirection));
    ObjectSetInteger(0, "DisplayTrend", OBJPROP_COLOR, trendColor);

    // V1.03_LongBias新增：更新做多偏好显示
    string biasText = StringFormat("做多偏好: %.1fx | 做空减弱: %.1fx",
                                    InpLongBiasCoefficient,
                                    InpShortBiasCoefficient);
    ObjectSetString(0, "DisplayBias", OBJPROP_TEXT, biasText);
    ObjectSetInteger(0, "DisplayBias", OBJPROP_COLOR, InpDisplayColorBullish);
}

// 删除Display面板
void DeleteDisplayPanel()
{
    ObjectDelete(0, "DisplayTitle");
    ObjectDelete(0, "DisplayStatus");
    ObjectDelete(0, "DisplayMarket");
    ObjectDelete(0, "DisplayTrend");
    ObjectDelete(0, "DisplayMTF");
    ObjectDelete(0, "DisplayPrice");
    ObjectDelete(0, "DisplayDailyPnL");
    ObjectDelete(0, "DisplayTrades");
    ObjectDelete(0, "DisplayWinRate");
    ObjectDelete(0, "DisplayStreak");
    ObjectDelete(0, "DisplayPositions");
    ObjectDelete(0, "DisplayTime");
    ObjectDelete(0, "DisplayBias");
}

// 更新Display数据
void UpdateDisplayData(string status, string marketType, string trendDirection,
                       double dailyProfit, double dailyProfitPercent,
                       int totalTrades, int dailyTrades, int wins, int losses,
                       int consecutiveWins, int consecutiveLosses, int openPositions,
                       double m5Trend, double m15Trend, double m30Trend, double h1Trend)
{
    displayInfo.status = status;
    displayInfo.marketType = marketType;
    displayInfo.trendDirection = trendDirection;
    displayInfo.dailyProfit = dailyProfit;
    displayInfo.dailyProfitPercent = dailyProfitPercent;
    displayInfo.totalTrades = totalTrades;
    displayInfo.dailyTrades = dailyTrades;
    displayInfo.wins = wins;
    displayInfo.losses = losses;

    if(totalTrades > 0)
        displayInfo.winRate = (double)wins / totalTrades * 100;
    else
        displayInfo.winRate = 0;

    displayInfo.consecutiveWins = consecutiveWins;
    displayInfo.consecutiveLosses = consecutiveLosses;
    displayInfo.openPositions = openPositions;
    displayInfo.m5TrendScore = m5Trend;
    displayInfo.m15TrendScore = m15Trend;
    displayInfo.m30TrendScore = m30Trend;
    displayInfo.h1TrendScore = h1Trend;

    UpdateDisplay();
}

// 获取市场类型名称
string GetMarketTypeName(MARKET_TYPE marketType)
{
    switch(marketType)
    {
        case MARKET_SINGLE_UP: return "单边上涨";
        case MARKET_SINGLE_DOWN: return "单边下跌";
        case MARKET_BOX_RANGE: return "箱体震荡";
        case MARKET_RANGE_UP: return "震荡上涨";
        case MARKET_RANGE_DOWN: return "震荡下跌";
        case MARKET_BREAKOUT_UP: return "向上突破";
        case MARKET_BREAKOUT_DOWN: return "向下突破";
        case MARKET_UNKNOWN: return "未知";
        default: return "其他";
    }
}

// 获取趋势方向名称
string GetTrendDirectionName()
{
    if(!InpUseMultiTimeframe)
    {
        // 使用5分钟指标判断
        if(ArraySize(rsiValue) > 0 && ArraySize(macdMain) > 0)
        {
            if(rsiValue[0] > 50 && macdMain[0] > 0)
                return "看涨";
            else if(rsiValue[0] < 50 && macdMain[0] < 0)
                return "看跌";
        }
        return "中性";
    }
    else
    {
        // V1.03_LongBias：使用做多偏好后的趋势判断
        double biasedUp = currentMTFTrend.upScore * InpLongBiasCoefficient;
        double biasedDown = currentMTFTrend.downScore * InpShortBiasCoefficient;
        double avgTrend = biasedUp - biasedDown;

        if(avgTrend > InpMTF_UpTrendThreshold)
            return "看涨(偏好)";
        else if(avgTrend < -InpMTF_UpTrendThreshold)
            return "看跌";
        else
            return "中性";
    }
}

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
    //ArraySetAsSeries(kdjJ, true);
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
    dailyStartBalance = AccountInfoDouble(ACCOUNT_BALANCE);

    // 初始化持仓信息数组
    ArrayResize(positionInfos, 0);

    // 初始化多周期趋势
    currentMTFTrend.upScore = 0;
    currentMTFTrend.downScore = 0;
    currentMTFTrend.rangeScore = 0;

    // 初始化Display信息
    displayInfo.version = "V1.03_LongBias";
    displayInfo.status = "初始化中";
    displayInfo.marketType = "未知";
    displayInfo.trendDirection = "中性";
    displayInfo.currentPrice = 0;
    displayInfo.dailyProfit = 0;
    displayInfo.dailyProfitPercent = 0;
    displayInfo.totalTrades = 0;
    displayInfo.dailyTrades = 0;
    displayInfo.wins = 0;
    displayInfo.losses = 0;
    displayInfo.winRate = 0;
    displayInfo.consecutiveWins = 0;
    displayInfo.consecutiveLosses = 0;
    displayInfo.openPositions = 0;
    displayInfo.m5TrendScore = 0;
    displayInfo.m15TrendScore = 0;
    displayInfo.m30TrendScore = 0;
    displayInfo.h1TrendScore = 0;
    displayInfo.lastUpdateTime = 0;

    // 创建Display面板
    CreateDisplayPanel();

    // 获取当前日期
    MqlDateTime dt;
    TimeCurrent(dt);
    currentDay = StringToTime(StringFormat(dt.year, "-", dt.mon, "-", dt.day));

    Print("HuluEA V1.03_LongBias初始化成功! Symbol: ", InpSymbol, ", Magic: ", InpMagicNumber);
    Print("特性: 动态手数管理 (0.01-0.10), 24小时全天交易");
    Print("V1.03_LongBias新增: 做多信号偏好系数=", InpLongBiasCoefficient, ", 做空信号减弱系数=", InpShortBiasCoefficient);
    Print("V1.03_LongBias: 多周期权重: M5=", InpMTF_Weight_M5, " M15=", InpMTF_Weight_M15, " M30=", InpMTF_Weight_M30, " H1=", InpMTF_Weight_H1);
    Print("V1.03_LongBias: 上涨趋势阈值=", InpMTF_UpTrendThreshold, ", 下跌趋势阈值=", InpMTF_DownTrendThreshold);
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

    // 删除Display面板
    DeleteDisplayPanel();

    Print("HuluEA V1.03_LongBias已卸载");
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
        Print("不在交易时间", CheckTradingTime()); 
        return;
    }

    // 更新指标数据
    if(!UpdateIndicators())
    {
        Print("False 更新指标数据! UpdateIndicators");
        return;
    }
    Print("22222");

    // V1.03_LongBias优化：更新多周期趋势（应用做多偏好）
    if(InpUseMultiTimeframe && TimeCurrent() - lastMTFCheck > PeriodSeconds(PERIOD_M15))
    {
        Print("33333");
        UpdateMultiTimeframeTrend();
        lastMTFCheck = TimeCurrent();
    }

    // 判断市场类型
    if(TimeCurrent() - lastMarketCheck > PeriodSeconds(InpTradeTimeframe))
    {
        Print("44444");
        currentMarketType = DetermineMarketType();
        lastMarketCheck = TimeCurrent();
    }

    // V1.03_LongBias优化：更新Display信息
    double currentEquity = AccountInfoDouble(ACCOUNT_EQUITY);
    double dailyProfit = currentEquity - dailyEquity;
    double dailyProfitPercent = (dailyEquity > 0) ? (dailyProfit / dailyEquity * 100) : 0;

    // V1.03_LongBias：应用做多偏好后的趋势得分
    double biasedUp = currentMTFTrend.upScore * InpLongBiasCoefficient;
    double biasedDown = currentMTFTrend.downScore * InpShortBiasCoefficient;
    double biasedNet = biasedUp - biasedDown;
    
    Print("55555");
    UpdateDisplayData("运行中",
                      GetMarketTypeName(currentMarketType),
                      GetTrendDirectionName(),
                      dailyProfit,
                      dailyProfitPercent,
                      totalTradesCount,
                      dailyTradeCount,
                      totalWins,
                      totalLosses,
                      0,  // consecutiveWins - 需要跟踪
                      consecutiveLosses,
                      GetCurrentOrderCount(),
                      biasedUp,
                      biasedDown,
                      currentMTFTrend.rangeScore,
                      biasedNet);

    // 根据市场类型执行交易逻辑
    Print("666666");
    ExecuteTradeLogic();
      
    Print("77777");
    // 管理现有持仓
    ManagePositions();
    Print("88888");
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
        dailyStartBalance = AccountInfoDouble(ACCOUNT_BALANCE);
        dailyTradeCount = 0;
        consecutiveLosses = 0;  // 新的一天重置连续亏损

        Print("新的一天开始,日期: ", TimeToString(todayDate, TIME_DATE), ", 初始权益: ", dailyEquity, ", 初始余额: ", dailyStartBalance);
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
//| 检查每日回撤 - 基于当前余额                            |
//+------------------------------------------------------------------+
bool CheckDailyDrawdown()
{
    double currentEquity = AccountInfoDouble(ACCOUNT_EQUITY);
    double currentBalance = AccountInfoDouble(ACCOUNT_BALANCE);

    if(dailyStartBalance == 0)
    {
        dailyStartBalance = currentBalance;
        return false;
    }

    double drawdown = MathAbs(currentBalance - dailyStartBalance) / dailyStartBalance * 100;
    Print("当日回撤: ", DoubleToString(drawdown, 1));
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
    printf("111--");
    if(CopyBuffer(macdHandle, 0, 0, 5, macdMain) < 5) return false;
    printf("112--");
    if(CopyBuffer(macdHandle, 1, 0, 5, macdSignal) < 5) return false;
    printf("1121--");
    if(CopyBuffer(macdHandle, 1, 0, 5, macdHistogram) < 5) return false;
    printf("113--");
    if(CopyBuffer(kdjHandle, 0, 0, 5, kdjK) < 5) return false;
    printf("114--");
    if(CopyBuffer(kdjHandle, 1, 0, 5, kdjD) < 5) return false;
    printf("115--");
    //if(CopyBuffer(kdjHandle, 2, 0, 5, kdjJ) < 5) return false;
    printf("116--");
    if(CopyBuffer(bbHandle, 0, 0, 5, bbMiddle) < 5) return false;
    printf("117--");
    if(CopyBuffer(bbHandle, 1, 0, 5, bbUpper) < 5) return false;
    printf("118--");
    if(CopyBuffer(bbHandle, 2, 0, 5, bbLower) < 5) return false;
    printf("119--");
    if(CopyBuffer(atrHandle, 0, 0, 5, atrValue) < 5) return false;
    printf("1110--");
    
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
        printf("121--");
        if(CopyBuffer(m15_macdHandle, 0, 0, 3, m15_macdMain) < 3) return false;
        printf("122--");
        if(CopyBuffer(m15_macdHandle, 1, 0, 3, m15_macdSignal) < 3) return false;
        printf("123--");
        if(CopyBuffer(m15_macdHandle, 1, 0, 3, m15_macdHistogram) < 3) return false;
        printf("1231--");
        if(CopyBuffer(m15_emaHandle, 0, 0, 3, m15_emaValue) < 3) return false;
        printf("124--");

        for(int i = 0; i < 3; i++)
        {
            m15_macdHistogram[i] = m15_macdMain[i] - m15_macdSignal[i];
        }

        // 30分钟
        if(CopyBuffer(m30_rsiHandle, 0, 0, 3, m30_rsiValue) < 3) return false;
        printf("1--");
        if(CopyBuffer(m30_macdHandle, 0, 0, 3, m30_macdMain) < 3) return false;
        printf("131--");
        if(CopyBuffer(m30_macdHandle, 1, 0, 3, m30_macdSignal) < 3) return false;
        printf("132--");
        if(CopyBuffer(m30_macdHandle, 1, 0, 3, m30_macdHistogram) < 3) return false;
        printf("1321--");
        if(CopyBuffer(m30_emaHandle, 0, 0, 3, m30_emaValue) < 3) return false;
        printf("133--");

        for(int i = 0; i < 3; i++)
        {
            m30_macdHistogram[i] = m30_macdMain[i] - m30_macdSignal[i];
        }

        // 1小时
        if(CopyBuffer(h1_rsiHandle, 0, 0, 3, h1_rsiValue) < 3) return false;
        printf("141--");
        if(CopyBuffer(h1_macdHandle, 0, 0, 3, h1_macdMain) < 3) return false;
        printf("141--");
        if(CopyBuffer(h1_macdHandle, 1, 0, 3, h1_macdSignal) < 3) return false;
        printf("143--");
        if(CopyBuffer(h1_macdHandle, 1, 0, 3, h1_macdHistogram) < 3) return false;
        printf("1431--");
        if(CopyBuffer(h1_emaHandle, 0, 0, 3, h1_emaValue) < 3) return false;
        printf("144--");
        if(CopyBuffer(h1_ema200Handle, 0, 0, 3, h1_ema200Value) < 3) return false;
        printf("145--");
        
        for(int i = 0; i < 3; i++)
        {
            h1_macdHistogram[i] = h1_macdMain[i] - h1_macdSignal[i];
        }
    }

    return true;
}

//+------------------------------------------------------------------+
//| 计算单个周期的趋势得分                                              |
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
//| V1.03_LongBias优化：更新多周期趋势（应用做多偏好）                            |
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

    // V1.03_LongBias优化：应用做多偏好系数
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
    currentMTFTrend.rangeScore = m5Range * InpMTF_Weight_M5 + m15Range * InpMTF_Weight_M15 +
                                 m30Range * InpMTF_Weight_M30 + h1Range * InpMTF_Weight_H1;

    // 输出多周期趋势信息（每30分钟）
    static datetime lastMTFPrint = 0;
    if(TimeCurrent() - lastMTFPrint > 1800)
    {
        Print("=== V1.03_LongBias 多周期趋势分析（做多偏好） ===");
        Print("原始上涨得分: ", DoubleToString(biasedM5Up + biasedM15Up + biasedM30Up + biasedH1Up, 1));
        Print("原始下跌得分: ", DoubleToString(biasedM5Down + biasedM15Down + biasedM30Down + biasedH1Down, 1));
        Print("加权上涨得分: ", DoubleToString(currentMTFTrend.upScore, 1));
        Print("加权下跌得分: ", DoubleToString(currentMTFTrend.downScore, 1));
        Print("震荡得分: ", DoubleToString(currentMTFTrend.rangeScore, 1));
        Print("净趋势: ", DoubleToString(currentMTFTrend.upScore - currentMTFTrend.downScore, 1));
        lastMTFPrint = TimeCurrent();
    }
}

//+------------------------------------------------------------------+
//| 判断市场类型 (V1.03_LongBias - 做多偏好版)                         |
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

    // V1.03_LongBias优化：使用做多偏好后的多周期趋势
    double upTrend = InpUseMultiTimeframe ? currentMTFTrend.upScore : 0;
    double downTrend = InpUseMultiTimeframe ? currentMTFTrend.downScore : 0;
    double rangeTrend = InpUseMultiTimeframe ? currentMTFTrend.rangeScore : 0;

    // 突破判断
    bool breakOutUp = (ask > currBBUpper);
    bool breakOutDown = (bid < currBBLower);

    // ========== 单边上涨判断 ==========
    // V1.03_LongBias优化：使用做多偏好，降低上涨趋势确认阈值
    bool strongUpTrend = (upTrend > downTrend && upTrend > rangeTrend && upTrend > InpMTF_UpTrendThreshold);

    if(currRSI > 50 && macdUp && currKDJ_K > currKDJ_D && bbWidth > InpMinBBWidth)
    {
        if(!InpUseMultiTimeframe || strongUpTrend)
            return MARKET_SINGLE_UP;
    }

    // ========== 单边下跌判断 ==========
    // V1.03_LongBias优化：提高下跌趋势确认阈值，更难确认下跌
    bool strongDownTrend = (downTrend > upTrend && downTrend > rangeTrend && downTrend > InpMTF_DownTrendThreshold);

    if(currRSI < 50 && macdDown && currKDJ_K < currKDJ_D && bbWidth > InpMinBBWidth)
    {
        if(!InpUseMultiTimeframe || strongDownTrend)
            return MARKET_SINGLE_DOWN;
    }

    // ========== 箱体震荡判断 ==========
    bool strongRange = (rangeTrend > upTrend && rangeTrend > downTrend && rangeTrend > 30);

    if(rsiMidRange && MathAbs(currMACD) < 2 && bbWidth < 0.02)
    {
        if(!InpUseMultiTimeframe || strongRange)
            return MARKET_BOX_RANGE;
    }

    // ========== 震荡上涨判断 ==========
    // V1.03_LongBias优化：震荡上涨更容易被识别（做多偏好）
    bool rangeUp = (rangeTrend > 20 && upTrend > 15);

    if(currRSI > 45 && currRSI < 65 && currMACD > 0)
    {
        if(!InpUseMultiTimeframe || rangeUp)
            return MARKET_RANGE_UP;
    }

    // ========== 震荡下跌判断 ==========
    // V1.03_LongBias优化：震荡下跌更难被识别（做空减弱）
    bool rangeDown = (rangeTrend > 30 && downTrend > 25);

    if(currRSI > 35 && currRSI < 55 && currMACD < 0)
    {
        if(!InpUseMultiTimeframe || rangeDown)
            return MARKET_RANGE_DOWN;
    }

    // ========== 向上突破判断 ==========
    // V1.03_LongBias优化：向上突破更容易被确认
    bool breakUpConfirmed = (upTrend > InpMTF_UpTrendThreshold - 10 && currMACD > currMACDSignal);

    if(breakOutUp && macdUp && currRSI > 45)
    {
        if(!InpUseMultiTimeframe || breakUpConfirmed)
            return MARKET_BREAKOUT_UP;
    }

    // ========== 向下突破判断 ==========
    // V1.03_LongBias优化：向下突破更难被确认
    bool breakDownConfirmed = (downTrend > InpMTF_DownTrendThreshold + 10 && currMACD < currMACDSignal);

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
//| 动态计算交易手数                                                  |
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
//| 计算动态止损止盈                                   |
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
//| 执行交易逻辑 (V1.03_LongBias优化版)                                  |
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
            // V1.03_LongBias优化：单边下跌条件更严格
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
            // V1.03_LongBias优化：震荡上涨条件更宽松
            if(ask < bbMiddle[0] && macdMain[0] > 0 && rsiValue[0] > 35)
            {
                CalculateDynamicSLTP(true, ask, sl, tp);
                OpenBuy(lotSize, sl, tp);
            }
            break;

        case MARKET_RANGE_DOWN:
            // V1.03_LongBias优化：震荡下跌条件更严格
            if(bid > bbMiddle[0] && macdMain[0] < 0 && rsiValue[0] < 65)
            {
                CalculateDynamicSLTP(false, bid, sl, tp);
                OpenSell(lotSize, sl, tp);
            }
            break;

        case MARKET_BREAKOUT_UP:
            // V1.03_LongBias优化：向上突破条件更宽松
            if(ask > bbUpper[0] && macdMain[0] > macdSignal[0] && rsiValue[0] > 40)  // 45->40
            {
                CalculateDynamicSLTP(true, ask, sl, tp);
                OpenBuy(lotSize, sl, tp);
            }
            break;

        case MARKET_BREAKOUT_DOWN:
            // V1.03_LongBias优化：向下突破条件更严格
            if(bid < bbLower[0] && macdMain[0] < macdSignal[0] && rsiValue[0] < 50)  // 55->50
            {
                CalculateDynamicSLTP(false, bid, sl, tp);
                OpenSell(lotSize, sl, tp);
            }
            break;

        default:
            printf("===== unkonwn market");
            break;
    }
}

//+------------------------------------------------------------------+
//| 开多单 (V1.03_LongBias优化版)                                                 |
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
        int barIndex = iBarShift(InpSymbol, PERIOD_M5,lastTradeTime);

        PositionInfo info;
        info.entryPrice = ask;
        info.highestProfit = 0;
        info.trailingActivated = false;
        info.entryIndex = barIndex;
        int idx = ArraySize(positionInfos);
        ArrayResize(positionInfos, idx + 1);
        positionInfos[idx] = info;

        Print("V1.03_LongBias 多单开仓成功! 价格: ", ask, " 手数: ", lotSize, " 止损: ", sl, " 止盈: ", tp);

        // V1.03_LongBias：输出做多偏好趋势信息
        if(InpUseMultiTimeframe)
        {
            double biasedUp = currentMTFTrend.upScore;
            double biasedDown = currentMTFTrend.downScore;
            Print("V1.03_LongBias 多周期趋势(做多偏好): 上涨加权=", DoubleToString(biasedUp, 1),
                  " 下跌加权=", DoubleToString(biasedDown, 1),
                  " 净趋势=", DoubleToString(biasedUp - biasedDown, 1));
        }
    }
    else
    {
        Print("多单开仓失败! 错误: ", GetLastError());
    }
}

//+------------------------------------------------------------------+
//| 开空单 (V1.03_LongBias优化版)                                                 |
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
        int barIndex = iBarShift(InpSymbol, PERIOD_M5,lastTradeTime);

        PositionInfo info;
        info.entryPrice = bid;
        info.highestProfit = 0;
        info.trailingActivated = false;
        info.entryIndex = barIndex;
        int idx = ArraySize(positionInfos);
        ArrayResize(positionInfos, idx + 1);
        positionInfos[idx] = info;

        Print("V1.03_LongBias 空单开仓成功! 价格: ", bid, " 手数: ", lotSize, " 止损: ", sl, " 止盈: ", tp);

        // V1.03_LongBias：输出做多偏好趋势信息
        if(InpUseMultiTimeframe)
        {
            double biasedUp = currentMTFTrend.upScore;
            double biasedDown = currentMTFTrend.downScore;
            Print("V1.03_LongBias 多周期趋势(做多偏好): 上涨加权=", DoubleToString(biasedUp, 1),
                  " 下跌加权=", DoubleToString(biasedDown, 1),
                  " 净趋势=", DoubleToString(biasedUp - biasedDown, 1));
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
//| 管理现有持仓                                        |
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
                    Print("V1.03_LongBias 止损平仓, 连续亏损: ", consecutiveLosses);
                }
                else
                {
                    consecutiveLosses = 0;
                    Print("V1.03_LongBias 止盈平仓, 重置连续亏损");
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
                                Print("V1.03_LongBias 多单移动止损: ", newSL, ", 当前价格: ", currentPrice);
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
                                Print("V1.03_LongBias 空单移动止损: ", newSL, ", 当前价格: ", currentPrice);
                            }
                        }
                    }
                }
            }
        }
    }
}
//+------------------------------------------------------------------+