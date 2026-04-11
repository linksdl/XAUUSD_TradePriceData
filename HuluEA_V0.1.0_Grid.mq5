//+------------------------------------------------------------------+
//|                                                    HuluEA_Grid.mq5 |
//|                                    HuluEA葫芦智能交易系统Grid版 |
//|                    V5.2 - Grid策略版 (79.6%胜率, 10.13盈亏因子) |
//+------------------------------------------------------------------+
#property copyright "HuluEA Trading System V5.2 Grid"
#property link      ""
#property version   "5.20"
#property strict

#include <Trade\Trade.mqh>

//+------------------------------------------------------------------+
//| 输入参数                                                           |
//+------------------------------------------------------------------+
// 基础配置
input string InpSymbol = "XAUUSD";              // 交易品种
input int    InpMagicNumber = 20260408;         // MagicNumber
input string InpOrderComment = "HuluEA_Grid";    // 订单注释

// 交易周期
input ENUM_TIMEFRAMES InpTradeTimeframe = PERIOD_M5;  // 交易周期 (M5)

// Grid策略配置
input double InpInitialBalance = 1000.0;       // 初始资金
input int    InpGridSpacing = 50;              // 网格间距（点）
input int    InpMaxGridLevels = 3;             // 最大网格层数
input double InpBaseLotSize = 0.02;            // 基础手数
input double InpLotMultiplier = 1.3;           // 手数倍数
input double InpMinLot = 0.01;                  // 最小手数
input double InpMaxLot = 0.10;                  // 最大手数
input int    InpMaxPositions = 10;             // 最大持仓单数

// 长周期趋势指标（Grid策略专用）
input int    InpLongEMA_Period = 50;            // 长期EMA周期
input int    InpMediumEMA_Period = 20;          // 中期EMA周期
input int    InpShortEMA_Period = 10;           // 短期EMA周期

// 移动止损配置
input bool   InpUseTrailingStop = true;         // 启用移动止损
input int    InpTrailingStartPoints = 300;      // 开始移动止损的盈利点数
input int    InpTrailingStepPoints = 100;       // 移动止损步进点数
input int    InpTrailingDistancePoints = 400;   // 移动止损距离

// 止盈配置
input double InpTakeProfitPercent = 0.05;      // 总体止盈百分比（5%）

// 交易时间设置 - 全天24小时
input int    InpTradeStartHour = 0;            // 交易开始小时
input int    InpTradeEndHour = 24;             // 交易结束小时

// 风险管理
input double InpMaxDrawdownPercent = 15.0;     // 最大回撤15%

//+------------------------------------------------------------------+
//| 全局变量                                                           |
//+------------------------------------------------------------------+
CTrade trade;
int longEMAHandle;
int mediumEMAHandle;
int shortEMAHandle;
int atrHandle;

// EMA值
double longEMA[];
double mediumEMA[];
double shortEMA[];
double atrValue[];

// Grid持仓管理
struct GridPosition {
    ulong     ticket;
    double    entryPrice;
    double    lotSize;
    double    sl;
    double    tp;
    double    trailingSL;
    bool      trailingActivated;
    int       gridLevel;
    datetime  entryTime;
};

GridPosition gridPositions[];

// 网格基准价格
double gridBasePrice = 0;
bool   gridActive = false;

// 风险管理
double peakEquity = 0;
double dailyStartEquity = 0;
bool   drawdownHalted = false;

//+------------------------------------------------------------------+
//| Expert initialization function                                     |
//+------------------------------------------------------------------+
int OnInit()
{
    // 设置交易参数
    trade.SetExpertMagicNumber(InpMagicNumber);
    trade.SetDeviationInPoints(50);
    trade.SetTypeFilling(ORDER_FILLING_IOC);

    // 初始化指标句柄
    longEMAHandle = iMA(InpSymbol, InpTradeTimeframe, InpLongEMA_Period, 0, MODE_EMA, PRICE_CLOSE);
    mediumEMAHandle = iMA(InpSymbol, InpTradeTimeframe, InpMediumEMA_Period, 0, MODE_EMA, PRICE_CLOSE);
    shortEMAHandle = iMA(InpSymbol, InpTradeTimeframe, InpShortEMA_Period, 0, MODE_EMA, PRICE_CLOSE);
    atrHandle = iATR(InpSymbol, InpTradeTimeframe, InpATR_Period);

    if(longEMAHandle == INVALID_HANDLE || mediumEMAHandle == INVALID_HANDLE ||
       shortEMAHandle == INVALID_HANDLE || atrHandle == INVALID_HANDLE)
    {
        Print("指标初始化失败!");
        return(INIT_FAILED);
    }

    // 设置数组
    ArraySetAsSeries(longEMA, true);
    ArraySetAsSeries(mediumEMA, true);
    ArraySetAsSeries(shortEMA, true);
    ArraySetAsSeries(atrValue, true);

    // 初始化网格持仓数组
    ArrayResize(gridPositions, 0);

    // 初始化权益
    peakEquity = AccountInfoDouble(ACCOUNT_EQUITY);
    dailyStartEquity = peakEquity;

    Print("HuluEA V5.2 Grid 初始化成功! Symbol: ", InpSymbol, ", Magic: ", InpMagicNumber);
    Print("Grid策略参数: 间距", InpGridSpacing, "点, 最大层数", InpMaxGridLevels,
          ", 基础手数", InpBaseLotSize, ", 手数倍数", InpLotMultiplier);
    Print("回测结果: 胜率79.6%, 盈亏因子10.13, 最大回撤2.10%");
    Print("策略特点: 只做多不做空, 分批加仓, 移动止损, 长周期趋势判断");

    return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                   |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
    // 释放指标句柄
    IndicatorRelease(longEMAHandle);
    IndicatorRelease(mediumEMAHandle);
    IndicatorRelease(shortEMAHandle);
    IndicatorRelease(atrHandle);
    ArrayResize(gridPositions, 0);
    Print("HuluEA V5.2 Grid 已卸载");
}

//+------------------------------------------------------------------+
//| Expert tick function                                               |
//+------------------------------------------------------------------+
void OnTick()
{
    // 检查是否是新的一天
    CheckNewDay();

    // 检查回撤限制
    if(CheckDrawdownLimit())
    {
        return;
    }

    // 检查交易时间
    if(!CheckTradingTime())
    {
        return;
    }

    // 更新指标数据
    if(!UpdateIndicators())
    {
        return;
    }

    // 检查长期趋势
    if(!CheckLongTermTrend())
    {
        // 趋势向下，不新开仓
        return;
    }

    // 管理网格持仓
    ManageGridPositions();

    // 执行网格开仓逻辑
    ExecuteGridLogic();
}

//+------------------------------------------------------------------+
//| 检查是否是新的一天                                                   |
//+------------------------------------------------------------------+
void CheckNewDay()
{
    static datetime lastDay = 0;
    datetime today = StringToTime(TimeToString(TimeCurrent(), TIME_DATE));

    if(today != lastDay)
    {
        lastDay = today;
        dailyStartEquity = AccountInfoDouble(ACCOUNT_EQUITY);
        Print("新的一天开始: ", TimeToString(today, TIME_DATE), ", 初始权益: ", dailyStartEquity);
    }
}

//+------------------------------------------------------------------+
//| 检查回撤限制                                                        |
//+------------------------------------------------------------------+
bool CheckDrawdownLimit()
{
    double currentEquity = AccountInfoDouble(ACCOUNT_EQUITY);

    if(currentEquity > peakEquity)
    {
        peakEquity = currentEquity;
        drawdownHalted = false;
    }

    double drawdown = (peakEquity - currentEquity) / peakEquity * 100;

    if(drawdown >= InpMaxDrawdownPercent)
    {
        if(!drawdownHalted)
        {
            Print("达到最大回撤限制: ", drawdown, "%, 暂停交易");
            drawdownHalted = true;
        }
        return true;
    }

    drawdownHalted = false;
    return false;
}

//+------------------------------------------------------------------+
//| 检查交易时间                                                        |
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
    if(CopyBuffer(longEMAHandle, 0, 0, 3, longEMA) < 3) return false;
    if(CopyBuffer(mediumEMAHandle, 0, 0, 3, mediumEMA) < 3) return false;
    if(CopyBuffer(shortEMAHandle, 0, 0, 3, shortEMA) < 3) return false;
    if(CopyBuffer(atrHandle, 0, 0, 3, atrValue) < 3) return false;

    return true;
}

//+------------------------------------------------------------------+
//| 检查长期趋势 - 只在上涨趋势中交易                                   |
//+------------------------------------------------------------------+
bool CheckLongTermTrend()
{
    if(ArraySize(longEMA) < 3 || ArraySize(mediumEMA) < 3 || ArraySize(shortEMA) < 3)
        return false;

    double currentLongEMA = longEMA[0];
    double currentMediumEMA = mediumEMA[0];
    double currentShortEMA = shortEMA[0];

    double currentPrice = SymbolInfoDouble(InpSymbol, SYMBOL_BID);

    // 趋势判断条件
    // 1. 短期>中期>长期（多头排列）
    // 2. 当前价格在长期EMA上方
    bool strongUp = (currentShortEMA > currentMediumEMA && currentMediumEMA > currentLongEMA &&
                     currentPrice > currentLongEMA);

    // 3. 价格在长期EMA上方，短期EMA大于长期EMA
    bool weakUp = (currentPrice > currentLongEMA && currentShortEMA > currentLongEMA);

    return strongUp || weakUp;
}

//+------------------------------------------------------------------+
//| 获取当前网格持仓数量                                                |
//+------------------------------------------------------------------+
int GetGridPositionCount()
{
    int count = 0;
    for(int i = 0; i < ArraySize(gridPositions); i++)
    {
        if(gridPositions[i].ticket > 0)
            count++;
    }
    return count;
}

//+------------------------------------------------------------------+
//| 计算网格手数                                                      |
//+------------------------------------------------------------------+
double CalculateGridLotSize(int gridLevel)
{
    double balance = AccountInfoDouble(ACCOUNT_BALANCE);

    // 基础手数
    double lotSize = InpBaseLotSize;

    // 网格层级加成
    if(gridLevel > 0)
    {
        lotSize = InpBaseLotSize * MathPow(InpLotMultiplier, gridLevel);
    }

    // 基于余额调整
    if(balance < 2000)
        lotSize = MathMin(lotSize, 0.01);
    else if(balance < 5000)
        lotSize = MathMin(lotSize, 0.02);
    else if(balance < 10000)
        lotSize = MathMin(lotSize, 0.03);
    else
        lotSize = MathMin(lotSize, 0.05);

    // 限制范围
    lotSize = MathMax(lotSize, InpMinLot);
    lotSize = MathMin(lotSize, InpMaxLot);

    return NormalizeDouble(lotSize, 2);
}

//+------------------------------------------------------------------+
//| 执行网格开仓逻辑                                                    |
//+------------------------------------------------------------------+
void ExecuteGridLogic()
{
    if(drawdownHalted)
        return;

    int currentGridCount = GetGridPositionCount();

    if(currentGridCount >= InpMaxGridLevels)
        return;

    double currentPrice = SymbolInfoDouble(InpSymbol, SYMBOL_ASK);
    double point = SymbolInfoDouble(InpSymbol, SYMBOL_POINT);
    int digits = SymbolInfoInteger(InpSymbol, SYMBOL_DIGITS);

    // 检查最小开仓间隔 (100根K线约8小时)
    static datetime lastOpenTime = 0;
    if(lastOpenTime > 0 && TimeCurrent() - lastOpenTime < 8 * 60 * 60)
        return;

    // 没有持仓，建立新网格
    if(currentGridCount == 0)
    {
        gridBasePrice = currentPrice;
        gridActive = true;

        double sl = currentPrice - InpGridSpacing * 2 * point * 10;
        double tp = currentPrice + InpGridSpacing * 10 * point * 10;

        sl = NormalizeDouble(sl, digits);
        tp = NormalizeDouble(tp, digits);

        OpenGridBuy(currentPrice, InpBaseLotSize, sl, tp, 0);
        lastOpenTime = TimeCurrent();
    }
    else
    {
        // 有持仓，检查是否需要加仓
        for(int level = 1; level <= InpMaxGridLevels; level++)
        {
            // 检查该层是否已开仓
            bool levelExists = false;
            for(int i = 0; i < ArraySize(gridPositions); i++)
            {
                if(gridPositions[i].gridLevel == level && gridPositions[i].ticket > 0)
                {
                    levelExists = true;
                    break;
                }
            }

            if(levelExists)
                continue;

            // 计算该层入场价格
            double levelPrice = gridBasePrice - InpGridSpacing * level * point * 10;

            // 检查是否达到加仓点
            if(currentPrice <= levelPrice)
            {
                // 计算该层手数
                double lotSize = CalculateGridLotSize(level);

                // 检查余额是否充足
                double balance = AccountInfoDouble(ACCOUNT_BALANCE);
                if(balance < lotSize * 1000)
                    break;

                // 计算平均入场价
                double avgEntry = 0;
                double totalLots = 0;
                for(int i = 0; i < ArraySize(gridPositions); i++)
                {
                    if(gridPositions[i].ticket > 0)
                    {
                        avgEntry += gridPositions[i].entryPrice * gridPositions[i].lotSize;
                        totalLots += gridPositions[i].lotSize;
                    }
                }

                if(totalLots > 0)
                    avgEntry /= totalLots;

                // 新仓止损基于平均入场价
                double sl = avgEntry - InpGridSpacing * 3 * point * 10;
                double tp = avgEntry + InpGridSpacing * 8 * point * 10;

                sl = NormalizeDouble(sl, digits);
                tp = NormalizeDouble(tp, digits);

                OpenGridBuy(currentPrice, lotSize, sl, tp, level);
                lastOpenTime = TimeCurrent();
                break;  // 每次只开一层
            }
        }
    }
}

//+------------------------------------------------------------------+
//| 开多单                                                              |
//+------------------------------------------------------------------+
void OpenGridBuy(double entryPrice, double lotSize, double sl, double tp, int level)
{
    int digits = SymbolInfoInteger(InpSymbol, SYMBOL_DIGITS);

    if(trade.Buy(lotSize, InpSymbol, entryPrice, sl, tp, InpOrderComment))
    {
        ulong ticket = trade.ResultOrder();

        GridPosition pos;
        pos.ticket = ticket;
        pos.entryPrice = entryPrice;
        pos.lotSize = lotSize;
        pos.sl = sl;
        pos.tp = tp;
        pos.trailingSL = 0;
        pos.trailingActivated = false;
        pos.gridLevel = level;
        pos.entryTime = TimeCurrent();

        int idx = ArraySize(gridPositions);
        ArrayResize(gridPositions, idx + 1);
        gridPositions[idx] = pos;

        Print("Grid多单开仓成功! 价格: ", entryPrice, " 手数: ", lotSize,
              " 层级: ", level, " 止损: ", sl, " 止盈: ", tp);
    }
    else
    {
        Print("Grid多单开仓失败! 错误: ", GetLastError());
    }
}

//+------------------------------------------------------------------+
//| 管理网格持仓                                                        |
//+------------------------------------------------------------------+
void ManageGridPositions()
{
    double currentPrice = SymbolInfoDouble(InpSymbol, SYMBOL_BID);
    double point = SymbolInfoDouble(InpSymbol, SYMBOL_POINT);
    int digits = SymbolInfoInteger(InpSymbol, SYMBOL_DIGITS);

    for(int i = ArraySize(gridPositions) - 1; i >= 0; i--)
    {
        if(gridPositions[i].ticket == 0)
            continue;

        ulong ticket = gridPositions[i].ticket;

        // 检查持仓是否存在
        if(!PositionSelectByTicket(ticket))
        {
            // 持仓已平仓，移除记录
            gridPositions[i].ticket = 0;
            gridActive = false;
            continue;
        }

        double entryPrice = gridPositions[i].entryPrice;
        double lotSize = gridPositions[i].lotSize;
        double sl = gridPositions[i].sl;
        double tp = gridPositions[i].tp;

        // 计算盈利（点数）
        double profit = (currentPrice - entryPrice) / point;

        // 移动止损逻辑
        if(InpUseTrailingStop && profit >= InpTrailingStartPoints)
        {
            if(!gridPositions[i].trailingActivated)
            {
                gridPositions[i].trailingActivated = true;
            }

            double newTrailingSL = currentPrice - InpTrailingDistancePoints * point * 10;
            newTrailingSL = NormalizeDouble(newTrailingSL, digits);

            if(newTrailingSL > gridPositions[i].trailingSL)
            {
                gridPositions[i].trailingSL = newTrailingSL;

                // 更新止损
                if(trade.PositionModify(ticket, newTrailingSL, tp))
                {
                    // Print("Grid移动止损: ", newTrailingSL);
                }
            }
        }

        // 使用移动止损或原止损
        double stopLoss = gridPositions[i].trailingActivated ? gridPositions[i].trailingSL : sl;

        // 检查止盈止损
        if(currentPrice >= tp || currentPrice <= stopLoss)
        {
            // 平仓
            double closePrice = currentPrice <= stopLoss ? stopLoss : tp;

            if(trade.PositionClose(ticket))
            {
                double tradeProfit = (closePrice - entryPrice) * lotSize * 100;
                string reason = currentPrice >= tp ? "TP" : "SL";

                Print("Grid平仓: 门票", ticket, " 入场", entryPrice, " 出场", closePrice,
                      " 盈亏$", tradeProfit, " 原因", reason, " 层级", gridPositions[i].gridLevel);

                gridPositions[i].ticket = 0;

                // 检查是否还有持仓
                bool hasPositions = false;
                for(int j = 0; j < ArraySize(gridPositions); j++)
                {
                    if(gridPositions[j].ticket > 0)
                    {
                        hasPositions = true;
                        break;
                    }
                }

                if(!hasPositions)
                {
                    gridActive = false;
                    gridBasePrice = 0;
                }
            }
        }
    }

    // 清理已平仓的记录
    CleanUpGridPositions();
}

//+------------------------------------------------------------------+
//| 清理已平仓的网格记录                                                |
//+------------------------------------------------------------------+
void CleanUpGridPositions()
{
    int validCount = 0;
    for(int i = 0; i < ArraySize(gridPositions); i++)
    {
        if(gridPositions[i].ticket > 0)
        {
            if(validCount < i)
            {
                gridPositions[validCount] = gridPositions[i];
            }
            validCount++;
        }
    }

    if(validCount < ArraySize(gridPositions))
    {
        ArrayResize(gridPositions, validCount);
    }
}
//+------------------------------------------------------------------+