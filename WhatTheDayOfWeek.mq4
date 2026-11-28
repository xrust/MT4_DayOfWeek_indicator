//+------------------------------------------------------------------+
//|                                             WhatTheDayOfWeek.mq4 |
//|           Copyright © 2026, Rustamzhan Salidzhanov Aka foreXrust |
//|                                           https://mt-remote.app/ |
//+------------------------------------------------------------------+
//|  The days of the week on the chart: a filled rectangle at the    |
//|  bottom edge, HeightPct % of the chart height (the price range   |
//|  on the screen), for each day from 00:00 to 24:00 of the server  |
//|  time. Saturday and Sunday - WeekendColor, Monday .. Friday - a  |
//|  color each; ShowWeekdays = false - the weekend only (as in 1.000)|
//|  ShowLabels - the name of the day (Mon, Tue ...) above its       |
//|  rectangle, in the lightened color of the day; the labels are not|
//|  drawn when the chart shows more than 45 days. Only the visible  |
//|  part of the history is drawn; the rectangles follow the scroll, |
//|  the zoom and the price scale.                                   |
//|  ShowHours - on the timeframes below H1 a vertical line at each  |
//|  full hour, as high as the strip, HourColor (white), and its     |
//|  number (the hour) above it; on a small scale every 2nd, 4th,    |
//|  6th or 12th hour only. The midnight has no number when the day  |
//|  names are shown (the name marks it).                            |
//|  The time axis has no gaps for the bars that do not exist, so on |
//|  a symbol that does not trade at the weekend (forex) there is    |
//|  nothing to fill on Saturday and Sunday (the weekdays are drawn).|
//+------------------------------------------------------------------+
#property copyright "Copyright © 2026, Rustamzhan Salidzhanov Aka foreXrust"
#property link      "https://mt-remote.app/"
#property version   "1.004"
#property strict
#property indicator_chart_window

input color  WeekendColor = C'0,0,200';       // Saturday, Sunday: color
input bool   ShowWeekdays = true;             // Weekdays: show
input color  MondayColor    = C'0,110,60';    // Monday: color
input color  TuesdayColor   = C'0,110,130';   // Tuesday: color
input color  WednesdayColor = C'110,60,150';  // Wednesday: color
input color  ThursdayColor  = C'150,100,0';   // Thursday: color
input color  FridayColor    = C'150,40,50';   // Friday: color
input bool   ShowLabels   = true;             // Labels: show the day names
input int    LabelSize    = 8;                // Labels: font size
input bool   ShowHours    = true;             // Hours: show the lines on the timeframes below H1
input color  HourColor    = clrWhite;         // Hours: line color
input double HeightPct    = 2.0;              // Height, % of the chart

#define PREFIX     "TZP_WE_"
#define MAX_LABEL_DAYS 45                     // more days on the screen - no labels
#define MAX_HOUR_LINES 500                    // more hours on the screen - no hour lines

datetime KeyL = 0, KeyR = 0;                  // the drawn state: the visible times, the price range
double   KeyMin = 0, KeyMax = 0;
double   KeyH = 0;

//+------------------------------------------------------------------+
int OnInit()
{
   if(HeightPct <= 0 || HeightPct > 50 || LabelSize < 4) return(INIT_PARAMETERS_INCORRECT);
   KeyL = 0;
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   ObjectsDeleteAll(0, PREFIX);
}

//+------------------------------------------------------------------+
//| The time of the bar shift (negative - the future, past the last  |
//| bar)                                                             |
//+------------------------------------------------------------------+
datetime ShiftTime(int shift)
{
   if(shift >= 0) return(Time[MathMin(shift, Bars - 1)]);
   return(Time[0] + (datetime)((long)(-shift) * PeriodSeconds()));
}

//+------------------------------------------------------------------+
//| The color of a day of the week (0 - Sunday .. 6 - Saturday);     |
//| clrNONE - the day is not drawn                                   |
//+------------------------------------------------------------------+
color DayColor(int dow)
{
   switch(dow)
   {
      case 0: case 6: return(WeekendColor);
      case 1: return(ShowWeekdays ? MondayColor : clrNONE);
      case 2: return(ShowWeekdays ? TuesdayColor : clrNONE);
      case 3: return(ShowWeekdays ? WednesdayColor : clrNONE);
      case 4: return(ShowWeekdays ? ThursdayColor : clrNONE);
      case 5: return(ShowWeekdays ? FridayColor : clrNONE);
   }
   return(clrNONE);
}

string DayName(int dow)
{
   string n[7] = {"Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"};
   return(n[dow]);
}

//+------------------------------------------------------------------+
//| The color halfway to white (the label of a day)                  |
//+------------------------------------------------------------------+
color Lighten(color c)
{
   int r = c & 0xFF, g = (c >> 8) & 0xFF, b = (c >> 16) & 0xFF;
   r += (255 - r) / 2; g += (255 - g) / 2; b += (255 - b) / 2;
   return((color)(r | (g << 8) | (b << 16)));
}

//+------------------------------------------------------------------+
//| The rectangles (and the labels) of the visible days              |
//+------------------------------------------------------------------+
void Draw()
{
   if(Bars < 2) return;
   int first = (int)ChartGetInteger(0, CHART_FIRST_VISIBLE_BAR);
   int vis   = (int)ChartGetInteger(0, CHART_VISIBLE_BARS);
   datetime tl = ShiftTime(first), tr = ShiftTime(first - vis + 1);
   double   pmin = ChartGetDouble(0, CHART_PRICE_MIN, 0), pmax = ChartGetDouble(0, CHART_PRICE_MAX, 0);
   if(tl == KeyL && tr == KeyR && pmin == KeyMin && pmax == KeyMax && HeightPct == KeyH) return;   // nothing moved
   KeyL = tl; KeyR = tr; KeyMin = pmin; KeyMax = pmax; KeyH = HeightPct;
   double top = pmin + (pmax - pmin) * HeightPct / 100.0;
   bool   labels = ShowLabels && (tr - tl) <= (datetime)MAX_LABEL_DAYS * 86400;
   //--- the days from the day before the left edge to the right edge
   datetime d = tl - tl % 86400 - 86400;
   for(; d <= tr; d += 86400)
   {
      int   dow = TimeDayOfWeek(d);
      color clr = DayColor(dow);
      if(clr == clrNONE) continue;
      string name = PREFIX + "R" + IntegerToString((long)d);
      if(ObjectFind(0, name) < 0)
      {
         ObjectCreate(0, name, OBJ_RECTANGLE, 0, d, top, d + 86400, pmin);
         ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
         ObjectSetInteger(0, name, OBJPROP_FILL, true);
         ObjectSetInteger(0, name, OBJPROP_BACK, true);
         ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      }
      else
      {
         ObjectMove(0, name, 0, d, top);
         ObjectMove(0, name, 1, d + 86400, pmin);
      }
      string lbl = PREFIX + "L" + IntegerToString((long)d);
      if(!labels) { ObjectDelete(0, lbl); continue; }
      if(ObjectFind(0, lbl) < 0)
      {
         ObjectCreate(0, lbl, OBJ_TEXT, 0, d + 600, top);
         ObjectSetString(0, lbl, OBJPROP_TEXT, "  " + DayName(dow));   // two spaces: a small indent from the day start
         ObjectSetInteger(0, lbl, OBJPROP_COLOR, Lighten(clr));
         ObjectSetInteger(0, lbl, OBJPROP_FONTSIZE, LabelSize);
         ObjectSetInteger(0, lbl, OBJPROP_ANCHOR, ANCHOR_LEFT_LOWER);
         ObjectSetInteger(0, lbl, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, lbl, OBJPROP_HIDDEN, true);
      }
      else
         ObjectMove(0, lbl, 0, d + 600, top);
   }
   //--- the hours (below H1): a vertical line of the strip height at each full hour
   bool hours = ShowHours && Period() < PERIOD_H1 && (tr - tl) <= (datetime)MAX_HOUR_LINES * 3600;
   int  hstep = 1;                                  // a number over every hstep-th hour: the labels must not touch
   if(hours)
   {
      double pxHour = (double)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS) / MathMax(vis, 1) * 3600.0 / PeriodSeconds();
      int    steps[5] = {1, 2, 4, 6, 12};
      for(int q = 0; q < 5; q++) { hstep = steps[q]; if(pxHour * hstep >= LabelSize * 3 + 8) break; }
   }
   if(hours)
      for(datetime h = tl - tl % 3600; h <= tr; h += 3600)
      {
         string hn = PREFIX + "H" + IntegerToString((long)h), hl = PREFIX + "N" + IntegerToString((long)h);
         if(ObjectFind(0, hn) < 0)
         {
            ObjectCreate(0, hn, OBJ_TREND, 0, h, pmin, h, top);
            ObjectSetInteger(0, hn, OBJPROP_COLOR, HourColor);
            ObjectSetInteger(0, hn, OBJPROP_WIDTH, 1);
            ObjectSetInteger(0, hn, OBJPROP_RAY, false);
            ObjectSetInteger(0, hn, OBJPROP_BACK, true);
            ObjectSetInteger(0, hn, OBJPROP_SELECTABLE, false);
            ObjectSetInteger(0, hn, OBJPROP_HIDDEN, true);
         }
         else
         {
            ObjectMove(0, hn, 0, h, pmin);
            ObjectMove(0, hn, 1, h, top);
         }
         int hh = TimeHour(h);
         if(hh % hstep != 0 || (hh == 0 && labels)) { ObjectDelete(0, hl); continue; }   // not this hour (the midnight has the day name)
         if(ObjectFind(0, hl) < 0)
         {
            ObjectCreate(0, hl, OBJ_TEXT, 0, h, top);
            ObjectSetString(0, hl, OBJPROP_TEXT, IntegerToString(hh));
            ObjectSetInteger(0, hl, OBJPROP_COLOR, HourColor);
            ObjectSetInteger(0, hl, OBJPROP_FONTSIZE, LabelSize);
            ObjectSetInteger(0, hl, OBJPROP_ANCHOR, ANCHOR_LOWER);
            ObjectSetInteger(0, hl, OBJPROP_SELECTABLE, false);
            ObjectSetInteger(0, hl, OBJPROP_HIDDEN, true);
         }
         else
            ObjectMove(0, hl, 0, h, top);
      }
   //--- the ones that went out of the screen are deleted (and the hour lines, if they are off)
   for(int k = ObjectsTotal() - 1; k >= 0; k--)
   {
      string nm = ObjectName(k);
      if(StringFind(nm, PREFIX) != 0) continue;
      string   kind = StringSubstr(nm, StringLen(PREFIX), 1);
      bool     isHour = (kind == "H" || kind == "N");
      datetime w = (datetime)StringToInteger(StringSubstr(nm, StringLen(PREFIX) + 1));   // after "R" / "L" / "H" / "N"
      if(isHour ? (!hours || w + 3600 < tl || w > tr) : (w + 86400 < tl || w > tr)) ObjectDelete(0, nm);
   }
   ChartRedraw();
}

//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[], const double &open[],
                const double &high[], const double &low[], const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
{
   Draw();
   return(rates_total);
}

//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
{
   if(id == CHARTEVENT_CHART_CHANGE) Draw();
}
