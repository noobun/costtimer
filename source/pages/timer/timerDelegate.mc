import Toybox.Lang;
import Toybox.WatchUi;
using WatchUi as Ui;
import Toybox.Application;
import Toybox.System;
import Toybox.Communications;
using Toybox.Graphics;
import Toybox.Attention;
using Toybox.Timer;

class TimerDelegate extends WatchUi.BehaviorDelegate {

    private var _view as TimerView;
    private var _manager;

    private var running=0;

    private var selection_keys = [
        "cost",
        "unit",
        "limit",
        "limit_type",
        "start"
    ];

    private var limit_type = [
        "min",
        "$"
    ];

    private var selected = 0;
    private var limit_type_selected = 0;

    private var payload = {
        "cost" => 1,
        "unit" => 1,
        "limit" => 1,
        "limit_type" => limit_type[limit_type_selected],
        "time_limit" => 60,
        "elapsed" => 0
    };

    var myTimer = new Timer.Timer();

    function initialize(manager, view_nr, subview_nr) {
        writeLog("codeDelegate:init", "",10);
        BehaviorDelegate.initialize();
        _manager = manager;
        _view = manager.getViewByIndex(view_nr, subview_nr);
        _view.setFocus(selection_keys[selected]);
    }

    function onKey(keyEvent as WatchUi.KeyEvent) as Lang.Boolean {
        eventHandling(keyEvent.getKey());
        return true;
    }

    function onSwipe(swipeEvent) {
        eventHandling(swipeEvent.getDirection());
        return true;
    }

    function onMenu() as Boolean {
        writeLog("timeDelegate:onMenu", "Menu Spawned", 100);
        return true;
    }

    function eventHandling(code){
        moveAround(code, _manager);
        writeLog("timeDelegate:moveAround", payload, 100);
    }

    function handlePayloadChange(direction) as Void {
        if(payload[selection_keys[selected]] instanceof Lang.Number){
            if(direction==-1 and payload[selection_keys[selected]] >0){
                payload[selection_keys[selected]] = payload[selection_keys[selected]] + direction;
            }
            if (direction==1 and payload[selection_keys[selected]] >=0){
                payload[selection_keys[selected]] = payload[selection_keys[selected]] + direction;
            }
            calculateTimeLimit();
            _view.setData(payload);
        }else if(selection_keys[selected].equals("limit_type")){
            limit_type_selected = (limit_type_selected + 1) % limit_type.size();
            payload["limit_type"]=limit_type[limit_type_selected];
            calculateTimeLimit();
            _view.setData(payload);
        }else if(selection_keys[selected].equals("start")){
            handleState();
        }else{}
    }

    function moveAround(code, _manager) as Void {
        if(code==4 || code==3){ // Forward
            if(running == 0){ // Prevent focus change if state is running
                selected=(selected + 1) % selection_keys.size();
                _view.setFocus(selection_keys[selected]);
                _view.setData(payload);
            }
        }
        if(code==5 || code==1){ // Back
            if(selected==selection_keys.size()-1){
                calculateTimeLimit();
                selected=0;
                _view.setFocus(selection_keys[selected]);
                _view.setData(payload);
            }else{
                WatchUi.popView(WatchUi.SLIDE_LEFT);
            }
        }
        if(code==8 || code==0){ // Down
            handlePayloadChange(-1);
        }
        if(code==13 || code==2){ // Up
            handlePayloadChange(1);
        }  
    }

    function timerCallback() as Void{
        payload["elapsed"]++;
        _view.secondCallback(); // Trigger refresh on view
        if(payload["time_limit"]-payload["elapsed"]<=0){
            timerFinish(); // Timer done!
        }
    }

    public function calculateTimeLimit() {
        if (payload["cost"]==0){
            payload["time_limit"] = 0;
        }else if (payload["limit"]==0){
            payload["time_limit"] = 0;
        }else if(payload["limit_type"].equals("$")){
            payload["time_limit"]=payload["unit"]*payload["limit"]/payload["cost"]*60; //SECONDS
        }else if(payload["limit_type"].equals("min")){
            payload["time_limit"]=payload["limit"]*60;
        }else{

        }
        payload["elapsed"] = 0;
    }

    public function handleState() as Void {
        writeLog("timeDelegate:moveAround", "Start", 100);
        running = running ^ 1;
        _view.triggerState(running);
        if(running == 1){
            //calculateTimeLimit();
            myTimer.start(method(:timerCallback), 1000, true);
        }
        else{
            myTimer.stop();
            
        }
        shortNotify();
        // _view.setData(payload); // Sync to transmit the running state
    }

    public function timerFinish() as Void{
        calculateTimeLimit(); // reset time_limit
        // _view.setData(payload); // reset view data
        handleState(); // toggle to off the timer
        var vibeData =
        [
            new Attention.VibeProfile(50, 500), // On for two seconds
            new Attention.VibeProfile(0, 500),  // Off for two seconds
            new Attention.VibeProfile(50, 500), // On for two seconds
            new Attention.VibeProfile(0, 500),  // Off for two seconds
            new Attention.VibeProfile(50, 500)  // on for two seconds
        ];
        Attention.vibrate(vibeData); // Notification
    }

    public function shortNotify() as Void{
        var vibeData =
        [
            new Attention.VibeProfile(50, 500), // On for two seconds
        ];
        Attention.vibrate(vibeData); // Notification
    }
}