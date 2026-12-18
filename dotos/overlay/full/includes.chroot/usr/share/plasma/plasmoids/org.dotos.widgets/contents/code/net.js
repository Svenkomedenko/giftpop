.pragma library
// dotos widgets: network helpers and weather codes (no API keys needed)

var REFRESH_MS = 30 * 60 * 1000;   // never fetch more often than every 30 min

function get(url, cb) {
    var x = new XMLHttpRequest();
    x.onreadystatechange = function () {
        if (x.readyState === XMLHttpRequest.DONE) {
            if (x.status === 200) {
                cb(null, x.responseText);
            } else {
                cb("offline", null);
            }
        }
    };
    try {
        x.open("GET", url);
        x.send();
    } catch (e) {
        cb("offline", null);
    }
}

var WMO = {
    0: ["weather-clear", "Clear sky"], 1: ["weather-few-clouds", "Mainly clear"],
    2: ["weather-few-clouds", "Partly cloudy"], 3: ["weather-overcast", "Overcast"],
    45: ["weather-fog", "Fog"], 48: ["weather-fog", "Rime fog"],
    51: ["weather-showers-scattered", "Light drizzle"], 53: ["weather-showers-scattered", "Drizzle"],
    55: ["weather-showers", "Dense drizzle"], 56: ["weather-freezing-rain", "Freezing drizzle"],
    57: ["weather-freezing-rain", "Freezing drizzle"], 61: ["weather-showers-scattered", "Light rain"],
    63: ["weather-showers", "Rain"], 65: ["weather-showers", "Heavy rain"],
    66: ["weather-freezing-rain", "Freezing rain"], 67: ["weather-freezing-rain", "Freezing rain"],
    71: ["weather-snow-scattered", "Light snow"], 73: ["weather-snow", "Snow"],
    75: ["weather-snow", "Heavy snow"], 77: ["weather-snow", "Snow grains"],
    80: ["weather-showers-scattered", "Rain showers"], 81: ["weather-showers", "Rain showers"],
    82: ["weather-showers", "Violent showers"], 85: ["weather-snow-scattered", "Snow showers"],
    86: ["weather-snow", "Snow showers"], 95: ["weather-storm", "Thunderstorm"],
    96: ["weather-storm", "Thunderstorm, hail"], 99: ["weather-storm", "Thunderstorm, hail"]
};

function wmo(code) {
    return WMO[code] || WMO[3];
}

function weatherUrl(lat, lon, fahrenheit) {
    return "https://api.open-meteo.com/v1/forecast?latitude=" + lat + "&longitude=" + lon
        + "&current=temperature_2m,weather_code,is_day,wind_speed_10m,relative_humidity_2m"
        + "&daily=weather_code,temperature_2m_max,temperature_2m_min&timezone=auto&forecast_days=6"
        + (fahrenheit ? "&temperature_unit=fahrenheit" : "");
}

function geocodeUrl(name) {
    return "https://geocoding-api.open-meteo.com/v1/search?count=8&format=json&name=" + encodeURIComponent(name);
}

function parsePairs(text) {
    var out = [];
    var lines = (text || "").split("\n");
    for (var i = 0; i < lines.length; ++i) {
        var p = lines[i].split("|");
        if (p.length >= 2 && p[1].trim().length > 0) {
            out.push({ name: p[0].trim(), url: p.slice(1).join("|").trim() });
        }
    }
    return out;
}

function decode(s) {
    return s.replace(/<!\[CDATA\[([\s\S]*?)\]\]>/g, "$1")
            .replace(/&amp;/g, "&").replace(/&lt;/g, "<").replace(/&gt;/g, ">")
            .replace(/&quot;/g, "\"").replace(/&#39;/g, "'").replace(/<[^>]+>/g, "").trim();
}

function parseFeed(xml, source, max) {
    var items = [];
    var re = /<(item|entry)[\s>][\s\S]*?<\/\1>/g;
    var m;
    while ((m = re.exec(xml)) !== null && items.length < max) {
        var block = m[0];
        var t = /<title[^>]*>([\s\S]*?)<\/title>/.exec(block);
        var l = /<link[^>]*>([\s\S]*?)<\/link>/.exec(block);
        var href = /<link[^>]*href="([^"]+)"/.exec(block);
        if (t) {
            items.push({ source: source, title: decode(t[1]), link: l ? decode(l[1]) : (href ? href[1] : "") });
        }
    }
    return items;
}

function parseEcb(xml) {
    var rates = { "EUR": 1.0 };
    var re = /currency=['"]([A-Z]{3})['"]\s+rate=['"]([0-9.]+)['"]/g;
    var m;
    while ((m = re.exec(xml)) !== null) {
        rates[m[1]] = parseFloat(m[2]);
    }
    return rates;
}

function fresh(cacheText) {
    try {
        var c = JSON.parse(cacheText);
        return (Date.now() - c.time) < REFRESH_MS ? c : null;
    } catch (e) {
        return null;
    }
}

function cached(cacheText) {
    try {
        return JSON.parse(cacheText);
    } catch (e) {
        return null;
    }
}
