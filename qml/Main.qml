import QtQuick 2.12
import QtQuick.Controls 2.12
import Qt.labs.settings 1.1
import QtOrganizer 5.0

ApplicationWindow {
    id: win
    visible: true
    width: 420
    height: 900
    title: "Dagens översikt"
    color: "#07111b"

    property date now: new Date()
    property string cityName: "Härnösand"
    property real latitude: 62.6323
    property real longitude: 17.9379
    property string weatherText: "Hämtar väder…"
    property string weatherTemp: "—°"
    property string acknowledgedJson: "{}"
    property var overdueRows: []
    property real uiScale: Math.max(1.0, width / 420.0)
    property real textScale: 2.0

    Settings {
        id: settings
        property alias city: win.cityName
        property alias lat: win.latitude
        property alias lon: win.longitude
        property alias ackJson: win.acknowledgedJson
    }

    function refreshClock() {
        now = new Date()
        refreshOverdue()
    }

    function refreshOverdue() {
        var list = []
        var current = new Date()
        var ack = {}
        try { ack = JSON.parse(acknowledgedJson || "{}") } catch (e) { ack = {} }
        for (var i = 0; i < calendarModel.items.length; i++) {
            var item = calendarModel.items[i]
            if (!item) continue
            var eventTime = item.detail(EventTime)
            if (!eventTime || !eventTime.startDateTime) continue
            var start = new Date(eventTime.startDateTime)
            if (isNaN(start.getTime())) continue
            var reminders = item.details(Reminder)
            for (var r = 0; r < reminders.length; r++) {
                var seconds = Number(reminders[r].secondsBeforeStart)
                if (isNaN(seconds)) seconds = 0
                var due = new Date(start.getTime() - seconds * 1000)
                var key = item.itemId + "|" + due.getTime()
                if (due < current && due > new Date(current.getTime() - 14 * 86400000) && !ack[key]) {
                    list.push({ key: key, title: item.displayLabel || "Kalenderhändelse", due: due })
                }
            }
        }
        list.sort(function(a, b) { return a.due - b.due })
        overdueRows = list
    }

    function acknowledge(key) {
        var ack = {}
        try { ack = JSON.parse(acknowledgedJson || "{}") } catch (e) { ack = {} }
        ack[key] = true
        acknowledgedJson = JSON.stringify(ack)
        refreshOverdue()
    }

    function loadWeather() {
        var xhr = new XMLHttpRequest()
        var url = "https://api.open-meteo.com/v1/forecast?latitude=" + latitude +
                  "&longitude=" + longitude +
                  "&current=temperature_2m,weather_code,wind_speed_10m&timezone=auto"
        xhr.open("GET", url)
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            if (xhr.status === 200) {
                try {
                    var data = JSON.parse(xhr.responseText)
                    weatherTemp = Math.round(data.current.temperature_2m) + "°"
                    var code = data.current.weather_code
                    var labels = ({0:"Klart",1:"Mestadels klart",2:"Halvklart",3:"Mulet",45:"Dimma",48:"Dimma",51:"Duggregn",53:"Duggregn",55:"Duggregn",61:"Regn",63:"Regn",65:"Kraftigt regn",71:"Snö",73:"Snö",75:"Kraftigt snöfall",80:"Regnskurar",81:"Regnskurar",82:"Kraftiga skurar",95:"Åska"})
                    weatherText = (labels[code] || "Väder") + " · vind " + Math.round(data.current.wind_speed_10m) + " km/h"
                } catch(e) { weatherText = "Kunde inte läsa väderdata" }
            } else weatherText = "Väderdata ej tillgänglig"
        }
        xhr.send()
    }

    OrganizerModel {
        id: calendarModel
        manager: "eds"
        startPeriod: { var d = new Date(); d.setHours(0,0,0,0); return d }
        endPeriod: { var d = new Date(); d.setDate(d.getDate() + 8); d.setHours(23,59,59,999); return d }
        autoUpdate: true
        onModelChanged: win.refreshOverdue()
    }

    Timer { interval: 1000; repeat: true; running: true; onTriggered: win.refreshClock() }
    Timer { interval: 30 * 60 * 1000; repeat: true; running: true; onTriggered: win.loadWeather() }

    Component.onCompleted: {
        loadWeather()
        calendarModel.update()
        refreshOverdue()
    }

    // Fixed proportional panels: avoids the previous nested-layout stretching bug.
    Flickable {
        id: dashboardPage
        anchors.fill: parent
        contentWidth: width
        contentHeight: dashboard.height
        clip: true
        flickableDirection: Flickable.VerticalFlick

        Item {
        id: dashboard
        width: dashboardPage.width - 12
        height: dashboardPage.height * 2 - 12
        x: 6
        y: 6

        readonly property real gap: 14
        readonly property real usable: height - 4 * gap - footer.height
        readonly property real clockH: usable * 0.145
        readonly property real weatherH: usable * 0.115
        readonly property real calendarH: usable * 0.305
        readonly property real reminderH: usable * 0.435

        Rectangle {
            id: clockCard
            x: 0; y: 0; width: dashboard.width; height: dashboard.clockH
            radius: 12; color: "#102b40"; border.color: "#244a63"; border.width: 1
            Text {
                id: clockText
                x: 14; width: parent.width * 0.53; anchors.verticalCenter: parent.verticalCenter
                text: Qt.formatTime(win.now, "HH:mm")
                color: "white"; font.pixelSize: (Math.min(132, parent.height * 0.73)) * win.textScale; font.bold: true
                minimumPointSize: 1; fontSizeMode: Text.Fit; verticalAlignment: Text.AlignVCenter
            }
            Rectangle { x: parent.width * 0.56; y: parent.height * 0.14; width: 1.5; height: parent.height * 0.72; color: "#7897ad" }
            Column {
                x: parent.width * 0.59; width: parent.width * 0.39
                anchors.verticalCenter: parent.verticalCenter; spacing: 1
                Text { text: Qt.formatDate(win.now, "dddd"); color: "white"; font.pixelSize: (34) * win.textScale; font.bold: true; width: parent.width; elide: Text.ElideRight }
                Text { text: Qt.formatDate(win.now, "d MMMM yyyy"); color: "#e1edf6"; font.pixelSize: (27) * win.textScale; width: parent.width; elide: Text.ElideRight }
                Text { text: "VECKA " + Qt.formatDate(win.now, "ww"); color: "#a9c1d3"; font.pixelSize: (20) * win.textScale; font.bold: true }
            }
        }

        Rectangle {
            id: weatherCard
            x: 0; y: clockCard.height + dashboard.gap; width: dashboard.width; height: dashboard.weatherH
            radius: 12; color: "#102b40"; border.color: "#244a63"; border.width: 1
            Column {
                x: 14; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 130; spacing: 2
                Text { text: win.cityName; color: "white"; font.pixelSize: (34) * win.textScale; font.bold: true }
                Text { text: win.weatherText; color: "#dceaf4"; font.pixelSize: (23) * win.textScale; width: parent.width; elide: Text.ElideRight }
            }
            Text { anchors.right: parent.right; anchors.rightMargin: 16; anchors.verticalCenter: parent.verticalCenter; text: win.weatherTemp; color: "white"; font.pixelSize: (68) * win.textScale; font.weight: Font.Light }
        }

        Rectangle {
            id: calendarCard
            x: 0; y: weatherCard.y + weatherCard.height + dashboard.gap; width: dashboard.width; height: dashboard.calendarH
            radius: 12; color: "#102b40"; border.color: "#244a63"; border.width: 1
            Text { x: 28; y: 24; text: "KALENDER"; color: "white"; font.pixelSize: (34) * win.textScale; font.bold: true }
            Text { anchors.right: parent.right; anchors.rightMargin: 28; y: 36; text: "KOMMANDE 8 DAGAR"; color: "#a9c1d3"; font.pixelSize: (16) * win.textScale; font.bold: true }
            Text {
                anchors.left: parent.left; anchors.right: parent.right; anchors.leftMargin: 28; anchors.rightMargin: 28
                y: 148; visible: calendarModel.itemCount === 0
                text: "Inga kalenderhändelser visas. Kontrollera kalenderåtkomst i Ubuntu Touch."
                color: "#dceaf4"; font.pixelSize: (23) * win.textScale; wrapMode: Text.WordWrap
            }
            ListView {
                id: eventList
                x: 28; y: 124; width: parent.width - 56; height: parent.height - 144
                clip: true; spacing: 2; model: calendarModel
                delegate: Item {
                    width: eventList.width; height: 112
                    property var ev: model.item
                    property var evTime: ev ? ev.detail(EventTime) : null
                    property date start: evTime && evTime.startDateTime ? new Date(evTime.startDateTime) : new Date(0)
                    Row {
                        anchors.fill: parent; spacing: 18
                        Text { width: 120; anchors.verticalCenter: parent.verticalCenter; text: Qt.formatDate(start, "ddd d/M"); color: "#9bcaff"; font.pixelSize: (21) * win.textScale; font.bold: true; elide: Text.ElideRight }
                        Text { width: 90; anchors.verticalCenter: parent.verticalCenter; text: Qt.formatTime(start, "HH:mm"); color: "white"; font.pixelSize: (24) * win.textScale; font.bold: true }
                        Rectangle { width: 2; height: parent.height * 0.8; anchors.verticalCenter: parent.verticalCenter; color: "#6c94b0" }
                        Text { width: parent.width - 245; anchors.verticalCenter: parent.verticalCenter; text: ev ? ev.displayLabel : ""; color: "white"; font.pixelSize: (25) * win.textScale; font.bold: true; elide: Text.ElideRight }
                    }
                }
            }
        }

        Rectangle {
            id: reminderCard
            x: 0; y: calendarCard.y + calendarCard.height + dashboard.gap; width: dashboard.width; height: dashboard.reminderH
            radius: 12; color: overdueRows.length > 0 ? "#382326" : "#102b40"; border.color: overdueRows.length > 0 ? "#a94b4b" : "#244a63"; border.width: 1
            Text { x: 28; y: 24; width: parent.width - 160; text: "PASSERADE PÅMINNELSER"; color: overdueRows.length > 0 ? "#ffd0c8" : "white"; font.pixelSize: (31) * win.textScale; font.bold: true; elide: Text.ElideRight }
            Text { anchors.right: parent.right; anchors.rightMargin: 28; y: 20; text: overdueRows.length; color: "#ffd0c8"; font.pixelSize: (35) * win.textScale; font.bold: true }
            Text {
                x: 28; y: 128; width: parent.width - 56
                visible: overdueRows.length === 0
                text: "Inga okvitterade kalenderpåminnelser."
                color: "#dceaf4"; font.pixelSize: (24) * win.textScale; wrapMode: Text.WordWrap
            }
            Flickable {
                id: alarmScroll
                x: 20; y: 116; width: parent.width - 40; height: parent.height - 136
                clip: true; contentWidth: width; contentHeight: alarmColumn.height
                Column {
                    id: alarmColumn
                    width: alarmScroll.width; spacing: 16
                    Repeater {
                        model: overdueRows
                        delegate: Rectangle {
                            width: alarmColumn.width; height: 284; radius: 12
                            color: "#512c30"; border.color: "#ff665d"; border.width: 2
                            Rectangle { x: 0; y: 0; width: 16; height: parent.height; radius: 4; color: "#ff655b" }
                            Text { x: 40; y: 20; width: parent.width - 72; text: modelData.title; color: "white"; font.pixelSize: (31) * win.textScale; font.bold: true; elide: Text.ElideRight }
                            Text { x: 40; y: 98; text: "Förfallen " + Qt.formatDateTime(modelData.due, "d MMM kl. HH:mm"); color: "#ffc8c1"; font.pixelSize: 42 }
                            Rectangle {
                                x: 40; y: 164; width: parent.width - 80; height: 100; radius: 9
                                color: "#f1a33a"; border.color: "#ffd18b"; border.width: 1
                                Text { anchors.centerIn: parent; text: "KVITTERA LARM"; color: "#1a1b1c"; font.pixelSize: (23) * win.textScale; font.bold: true }
                                MouseArea { anchors.fill: parent; onClicked: win.acknowledge(modelData.key) }
                            }
                        }
                    }
                }
            }
        }

        Text {
            id: footer
            x: 0; y: reminderCard.y + reminderCard.height + 2; width: dashboard.width; height: 36
            text: "FAIRPHONE DASHBOARD  ·  VERSION 0.3.3"
            color: "#8298a9"; font.pixelSize: (13) * win.textScale; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        }
    }
}