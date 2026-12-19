##### OpenWeather
## .wt <kab/kota/kec>
## apikey dari www.openweathermap.org, ganti di bawah.
## .chanset <#channel> +weather
## butuh serbaserbiserbu.tcl (antiflood, formattedTXT, capitalize)
set apikey "1234567890ABCDEFGHIJKLMNOPQRSTUVWQYZ"
setudef flag weather
bind pub - .wt pub:weather
proc pub:weather {n u h c t} {
 if {![channel get $c weather]} {return}; if {[antiflood]} {putquick "notice $n :pelan pelan pak sopir!"; return}
 set t [formattedTXT $t]; if { $t == "" } {putquick "privmsg $c :Usage: .wt </kab/kota/kec>"; return}
 if {[catch {set weatherurl [http::geturl https://api.openweathermap.org/data/2.5/weather?appid=$::apikey&lang=id&units=metric&[http::formatQuery q $t] -timeout 3000]} error]} {putquick "privmsg $c :\0034ERROR:\003 $error"; return}
 set weatherdata [http::data $weatherurl]; set response [json::json2dict $weatherdata]; http::cleanup $weatherurl
 if {[dict get $response cod] != "200"} {putquick "privmsg $c :$t \0034»»\003 [dict get $response message]"; return}
 foreach var {name sys main weather wind clouds dt} {set $var [dict get $response $var]}
 set visibility [expr {[dict exists $response visibility] ? [dict get $response visibility] / 1000 : 0}]
 set country [dict get $sys country]
 set temp [expr {round([dict get $main temp])}]
 set feels [expr {round([dict get $main feels_like])}]
 set cloud [capitalize [dict get [lindex $weather 0] description]]
 set humidity [dict get $main humidity]
 set pressure [dict get $main pressure]
 set windspeed [expr {double(round(10*[dict get $wind speed]))/10}]
 set cloudcover [dict get $clouds all]
 set tzoff [dict get $response timezone]
 set tzlabel [format "UTC%+d" [expr {$tzoff / 3600}]]
 set dt "[clock format [expr {$dt + $tzoff}] -format "%d-%b-%Y %H:%M" -gmt 1] $tzlabel"
 set sunrise "[clock format [expr {[dict get $sys sunrise] + $tzoff}] -format "%H:%M:%S" -gmt 1] $tzlabel"
 set sunset "[clock format [expr {[dict get $sys sunset] + $tzoff}] -format "%H:%M:%S" -gmt 1] $tzlabel"
 putquick "PRIVMSG $c :\037Cuaca:\037 $name ($country) \0034-\003 $temp\°C ($feels\°C) \0034-\003 $cloud \0034-\003 \037Awan:\037 $cloudcover\% \0034-\003 \037Angin:\037 $windspeed\m\/s \0034-\003 \037Tekanan:\037 $pressure\hPa"
 putquick "PRIVMSG $c :\037Jarak Pandang:\037 $visibility\km \0034-\003 \037Kelembapan:\037 $humidity\% \0034-\003 \037Sunrise:\037 $sunrise \0034-\003 \037Sunset:\037 $sunset \0034-\003 \037Updated:\037 $dt"
}
putlog "+++ Weather TCL Loaded..."
