import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.System;
import Toybox.Communications;
using Toybox.Time.Gregorian as Calendar;
using Toybox.Time.Gregorian;
using Toybox.Time;

class MainEntry extends Application.AppBase {
    var manager;

    function initialize() {
        AppBase.initialize();
        writeLog("MainEntry:initialize", "Init done.", 100);
    }

    // onStart() is called on application start up
    function onStart(state as Dictionary?) as Void {
        var db=Application.loadResource(Rez.JsonData.currency);
        if(db.hasKey(Properties.getValue("currency"))){
            Storage.setValue("currency", db[Properties.getValue("currency")]);
        }else{
            Storage.setValue("currency", db["USD"]);
            WatchUi.showToast("Currency Unavailable", {:icon=>Rez.Drawables.warningToastIcon});
            writeLog("mainentry:onstart", "Unable to find selected currency", 100);
        }
        writeLog("mainentry:onstart", "Currency:"+Storage.getValue("currency"), 100);
        // writeLog("mainentry:onstart", db[Properties.getValue("currency")], 100);// .get(Properties.getValue("currency"));
    }

    // onStop() is called when your application is exiting
    function onStop(state as Dictionary?) as Void {

    }

    function onBackgroundData(data) {
        writeLog("MainEntry:OnBackgroundData", data, 100);
    }

    // Return the initial view of your application here
    function getInitialView(){
        //register for temporal events if they are supported
        manager = new ViewManager();
        return manager.getCurrentPage();
    }

    function onAppUpdate(){
        
    }

    function onAppInstall(){

    }
}