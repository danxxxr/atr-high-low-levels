//+------------------------------------------------------------------+
//|                                       ATR High-Low Levels.mq4    |
//|                                              Copyright, Daniyar T.|
//|                                    https://github.com/danxxxr    |
//+------------------------------------------------------------------+
#property copyright "Daniyar T."
#property link      "https://github.com/danxxxr"
#property version   "1.00"
#property strict
#property indicator_chart_window
#property indicator_buffers 0

//--- input parameters
extern int    ATRPeriod          = 20;              // ATR Period
extern color  NormalColor        = clrOrange;        // Color
extern color  CrossedColor       = clrRed;           // Crossed Color
extern int    MaxPeriodToDisplay = PERIOD_H1;         // Maximum Period To Display
extern string LabelFont          = "Arial";           // Label Font
extern int    LabelFontSize      = 8;                 // Label Font Size
extern string DATRLabelText      = "D ATR:";          // D ATR Label Text
extern int    LineStyle          = STYLE_DOT;         // Line Style

//--- object names
string NAME_UPPER_LINE  = "ATRHL_UpperLine";
string NAME_LOWER_LINE  = "ATRHL_LowerLine";
string NAME_UPPER_LABEL = "ATRHL_UpperLabel";
string NAME_LOWER_LABEL = "ATRHL_LowerLabel";

//+------------------------------------------------------------------+
int OnInit()
{
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   RemoveObjects();
}

//+------------------------------------------------------------------+
void RemoveObjects()
{
   ObjectDelete(0, NAME_UPPER_LINE);
   ObjectDelete(0, NAME_LOWER_LINE);
   ObjectDelete(0, NAME_UPPER_LABEL);
   ObjectDelete(0, NAME_LOWER_LABEL);
}

//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                 const int prev_calculated,
                 const datetime &time[],
                 const double &open[],
                 const double &high[],
                 const double &low[],
                 const double &close[],
                 const long &tick_volume[],
                 const long &volume[],
                 const int &spread[])
{
   //--- draw only on H1 and lower timeframes
   if(Period() > MaxPeriodToDisplay)
   {
      RemoveObjects();
      return(rates_total);
   }

   //--- current (still forming) daily bar defines "today"
   datetime dayStart = iTime(NULL, PERIOD_D1, 0);  // start of the current trading day
   double   dayLow    = iLow(NULL, PERIOD_D1, 0);  // today's low so far
   double   dayHigh   = iHigh(NULL, PERIOD_D1, 0); // today's high so far
   double   atrPrev   = iATR(NULL, PERIOD_D1, ATRPeriod, 1); // ATR(20) of the previous completed day

   double upperPrice = dayLow  + atrPrev;
   double lowerPrice = dayHigh - atrPrev;

   //--- if price has broken through either level, both lines turn red at once
   bool crossed = (Bid >= upperPrice) || (Bid <= lowerPrice);
   color lineColor = crossed ? CrossedColor : NormalColor;

   //--- lines run from the start of the day; RAY_RIGHT extends them past the right edge automatically
   datetime rightEdge = TimeCurrent();

   DrawLine(NAME_UPPER_LINE, dayStart, upperPrice, rightEdge, upperPrice, lineColor);
   DrawLine(NAME_LOWER_LINE, dayStart, lowerPrice, rightEdge, lowerPrice, lineColor);

   //--- 5/3-digit brokers quote an extra decimal, so 1 "point" label step = 10 raw Points
   double pointsAdj = (Digits == 3 || Digits == 5) ? 10.0 : 1.0;
   int    atrPoints = (int)MathRound(atrPrev / (Point * pointsAdj));

   string upperText = "  " + DoubleToStr(upperPrice, 4) + "    (" + DATRLabelText + " " + IntegerToString(atrPoints) + ")";
   string lowerText = "  " + DoubleToStr(lowerPrice, 4) + "    (" + DATRLabelText + " " + IntegerToString(atrPoints) + ")";

   //--- labels start 5 bars ahead of the current bar and extend to the right from that point
   datetime labelTime = time[0] + 5 * PeriodSeconds();

   // ANCHOR_LEFT_LOWER = text's bottom-left corner is pinned to the point -> text grows up and to the right, above the line
   DrawLabel(NAME_UPPER_LABEL, labelTime, upperPrice, upperText, lineColor, ANCHOR_LEFT_LOWER);
   // ANCHOR_LEFT_UPPER = text's top-left corner is pinned to the point -> text grows down and to the right, below the line
   DrawLabel(NAME_LOWER_LABEL, labelTime, lowerPrice, lowerText, lineColor, ANCHOR_LEFT_UPPER);

   return(rates_total);
}

//+------------------------------------------------------------------+
void DrawLine(string name, datetime t1, double p1, datetime t2, double p2, color clr)
{
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_TREND, 0, t1, p1, t2, p2);
      ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, true);
      ObjectSetInteger(0, name, OBJPROP_RAY_LEFT, false);
      ObjectSetInteger(0, name, OBJPROP_STYLE, LineStyle);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   }
   else
   {
      ObjectMove(0, name, 0, t1, p1);
      ObjectMove(0, name, 1, t2, p2);
   }
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
}

//+------------------------------------------------------------------+
void DrawLabel(string name, datetime t, double p, string text, color clr, int anchor)
{
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_TEXT, 0, t, p);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   }
   else
   {
      ObjectMove(0, name, 0, t, p);
   }
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetString(0, name, OBJPROP_FONT, LabelFont);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, LabelFontSize);
}
//+------------------------------------------------------------------+