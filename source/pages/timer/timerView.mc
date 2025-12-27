import Toybox.Graphics;
import Toybox.WatchUi;
using Toybox.Time;
using Toybox.Time.Gregorian;
import Toybox.Lang;
import Toybox.Application;
import Toybox.System;
import Toybox.Communications;

class TimerView extends WatchUi.View {

    var cost_passed=0.0;

    var left=0;

    private var running=0;

    var progress_load=0;

    var bottom_color = Graphics.COLOR_DK_GREEN;
    var progress_color = Graphics.COLOR_TRANSPARENT;

    var focus="cost";

    var _manager;

    var currency_symbol = (Storage.getValue("currency") as Dictionary).get("symbol");
    var print_symbol;

    private var payload = {
        "cost" => 1,
        "unit" => 1,
        "limit" => 1,
        "limit_type" => "min",
        "state" => 0,
        "time_limit" => 60,
        "elapsed" => 0
    };

    private var cost_per_second;

    private var background_selection = {
        "cost" => Graphics.COLOR_TRANSPARENT,
        "unit" => Graphics.COLOR_TRANSPARENT,
        "limit" => Graphics.COLOR_TRANSPARENT,
        "limit_type" => Graphics.COLOR_TRANSPARENT,
        "start" => Graphics.COLOR_TRANSPARENT
    };

    function initialize(manager, view_nr, subview_nr) {
        View.initialize();
        _manager = manager;
        writeLog("TimerView:Init", "Code Index:"+view_nr, 10);
    }

    // Load your resources here
    function onLayout(dc as Dc) as Void {
        WatchUi.requestUpdate();
    }

    function render_text_background_color(selection) as Void {
        var keys = background_selection.keys();
        for(var index=0; index<background_selection.size(); index++){
            var temp1 = keys[index];
            if(selection.equals(keys[index])){
                background_selection[keys[index]] = Graphics.COLOR_BLUE;
            }else{
                background_selection[keys[index]] = Graphics.COLOR_TRANSPARENT;
            }
        }
        // writeLog("TimerView:render", background_selection, 100);
    }

    // Called when this View is brought to the foreground. Restore
    // the state of this View and prepare it to be shown. This includes
    // loading resources into memory.
    function onShow() as Void {

    }

    function drawBackground(dc as Dc) as Void {
        dc.clear();

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.fillRectangle(0, 0, dc.getHeight(), dc.getHeight()*0.66);

        dc.setColor(bottom_color, bottom_color);
        dc.fillRectangle(0, dc.getHeight()*0.66, dc.getHeight(), dc.getHeight());

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_WHITE);
        dc.setPenWidth(3);
        dc.drawLine(0, dc.getHeight()*0.33, dc.getHeight(), dc.getHeight()*0.33);
        dc.drawLine(0, dc.getHeight()*0.66, dc.getHeight(), dc.getHeight()*0.66);

        dc.setColor(Graphics.COLOR_BLUE, Graphics.COLOR_BLUE);
        dc.setPenWidth(8);
        if(payload["elapsed"] != null && payload["elapsed"] != 0 && payload["time_limit"]!=null){
            var arc = 360-(1.0*payload["elapsed"]/payload["time_limit"])*360;
            dc.drawArc(dc.getHeight()/2, dc.getHeight()/2, dc.getHeight()/2, Graphics.ARC_COUNTER_CLOCKWISE, 0+90, arc+90);
        }else{
            dc.drawArc(dc.getHeight()/2, dc.getHeight()/2, dc.getHeight()/2, Graphics.ARC_COUNTER_CLOCKWISE, 90, 90);
        }
        
        if(focus.equals("start") and running==0){
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([[dc.getWidth()*0.05, dc.getWidth()/2*0.9], [dc.getWidth()*0.15, dc.getWidth()/2], [dc.getWidth()*0.05, dc.getWidth()/2*1.1]]);
        }
        if(running==1){
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(dc.getWidth()*0.05, dc.getWidth()/2*0.9, dc.getWidth()*0.1, dc.getWidth()*0.1);
        }
    }

    function drawForeground(dc as Dc) as Void {
        var median_part = dc.getTextDimensions("per", Graphics.FONT_SYSTEM_XTINY)[0].toFloat();
        dc.setColor(Graphics.COLOR_WHITE, background_selection["cost"]);
        dc.drawText(dc.getWidth()/2-median_part-dc.getTextDimensions(currency_symbol, Graphics.FONT_SYSTEM_XTINY)[0].toFloat(), dc.getHeight()*0.1, Graphics.FONT_SYSTEM_XTINY, payload["cost"].toString(), Graphics.TEXT_JUSTIFY_RIGHT);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(dc.getWidth()/2-median_part, dc.getHeight()*0.1, Graphics.FONT_SYSTEM_XTINY, currency_symbol, Graphics.TEXT_JUSTIFY_RIGHT);
        dc.drawText(dc.getWidth()*0.5, dc.getHeight()*0.1, Graphics.FONT_SYSTEM_XTINY, "per", Graphics.TEXT_JUSTIFY_CENTER);
        dc.setColor(Graphics.COLOR_WHITE, background_selection["unit"]);
        dc.drawText(dc.getWidth()/2+median_part, dc.getHeight()*0.1, Graphics.FONT_SYSTEM_XTINY, payload["unit"].toString(), Graphics.TEXT_JUSTIFY_LEFT);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(dc.getWidth()/2+median_part+dc.getTextDimensions(payload["unit"].toString(), Graphics.FONT_SYSTEM_XTINY)[0].toFloat(), dc.getHeight()*0.1, Graphics.FONT_SYSTEM_XTINY, "min", Graphics.TEXT_JUSTIFY_LEFT);


        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(dc.getWidth()*0.49, dc.getHeight()*0.2, Graphics.FONT_SYSTEM_XTINY, "limit: ", Graphics.TEXT_JUSTIFY_RIGHT);
        dc.setColor(Graphics.COLOR_WHITE, background_selection["limit"]);
        dc.drawText(dc.getWidth()*0.51, dc.getHeight()*0.2, Graphics.FONT_SYSTEM_XTINY, payload["limit"].toString(), Graphics.TEXT_JUSTIFY_LEFT);
        dc.setColor(Graphics.COLOR_WHITE, background_selection["limit_type"]);

        dc.drawText(dc.getWidth()*0.51+dc.getTextDimensions(payload["limit"].toString(), Graphics.FONT_SYSTEM_XTINY)[0].toFloat(), dc.getHeight()*0.2, Graphics.FONT_SYSTEM_XTINY, print_symbol, Graphics.TEXT_JUSTIFY_LEFT);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(dc.getWidth()/2, dc.getHeight()*0.35, Graphics.FONT_SYSTEM_TINY, "passed: "+(payload["elapsed"]/60).toNumber().toString()+"\'"+(payload["elapsed"]%60).toNumber().toString()+"\'\'", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(dc.getWidth()/2, dc.getHeight()*0.5, Graphics.FONT_SYSTEM_TINY, cost_passed.format("%.2f")+" "+currency_symbol+" used", Graphics.TEXT_JUSTIFY_CENTER);
        
        dc.drawText(dc.getWidth()/2, dc.getHeight()*0.7, Graphics.FONT_SYSTEM_XTINY, "time left", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(dc.getWidth()/2, dc.getHeight()*0.8, Graphics.FONT_SYSTEM_LARGE, (left/60).toNumber().toString()+"\'"+(left%60).toNumber().toString()+"\'\'", Graphics.TEXT_JUSTIFY_CENTER);
    
        // dc.setPenWidth(10);
        // dc.setColor(Graphics.COLOR_BLUE, Graphics.COLOR_TRANSPARENT);
        // dc.drawArc(dc.getWidth()/2, dc.getWidth()/2 , dc.getHeight()/2, Graphics.ARC_COUNTER_CLOCKWISE, 90, 90);
    }

    // Update the view
    function onUpdate(dc as Dc) as Void {
        writeLog("TimerView:onUpdate", "Done.", 100);

        cost_per_second=(payload["cost"]*1.0)/(payload["unit"]*60);
        left=payload["time_limit"]-payload["elapsed"];
        cost_passed=payload["elapsed"]*cost_per_second;

        if(payload["limit_type"].equals("min")){
            print_symbol="min";
        }else{
            print_symbol=currency_symbol;
        }

        View.onUpdate(dc);
        drawBackground(dc);
        drawForeground(dc);
    }

    // Called when this View is removed from the screen. Save the
    // state of this View here. This includes freeing resources from
    // memory.
    function onHide() as Void {

    }

    function setData(data) as Lang.Boolean {
        // Pass data payload to view
        payload=data;
        WatchUi.requestUpdate();
        return true;
    }

    function setFocus(payload) as Lang.Boolean {
        focus=payload;
        writeLog("TimerView:setFocus", focus, 100);
        render_text_background_color(focus);
        WatchUi.requestUpdate();
        return true;
    }

    function secondCallback() as Void {
        // time_passed += 1;
        // left = left-1;
        System.println(cost_passed);
        if(payload["time_limit"]==0 and payload["elapsed"]==payload["time_limit"]){
            writeLog("secondCallback", "Fail State Reached!!!", 100);
        }

        if(left<=payload["time_limit"] and left>=payload["time_limit"]*0.5){
            bottom_color=Graphics.COLOR_DK_GREEN;
        }else if(left<payload["time_limit"]*0.5 and left>=payload["time_limit"]*0.3){
            bottom_color=Graphics.COLOR_YELLOW;
        }else if(left<payload["time_limit"]*0.3){
            bottom_color=Graphics.COLOR_DK_RED;
        }else{

        }
        WatchUi.requestUpdate();
    }

    function triggerState(state) as Void{
        running = state;
        // if(running==1){
        //     setData(payload);
        // }
        WatchUi.requestUpdate();
    }
}
