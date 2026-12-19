##### AccuWeather
## .aw <kel/kec/kota>
## apikey dari https://developer.accuweather.com, ganti di bawah.
## .chanset <#channel> +weather
## butuh serbaserbiserbu.tcl (antiflood, formattedTXT, capitalize, useragent)
set apikey "1234567890ABCDEFGHIJKLMNOPQRSTUVWQYZ"
setudef flag weather
bind pub - .aw pub:accuweather
proc pub:accuweather {n u h c t} {
 if {![channel get $c weather]} {return}; if {[antiflood]} {putquick "notice $n :pelan pelan pak sopir!"; return}
 set t [formattedTXT $t]; if {$t == ""} {putquick "privmsg $c :.aw <kel/kec/kota>"; return}
 regsub -all {\s+} $t "%20" text
 catch {exec curl -X GET --connect-timeout 5 --max-time 60 --retry 5 --retry-delay 2 --retry-max-time 30 -s -A $::useragent https://dataservice.accuweather.com/locations/v1/cities/search?apikey=$::apikey&offset=1&language=id&q=$text 2>/dev/null} keydata; set keyjson [json::json2dict $keydata];
 if {[dict exists $keyjson Code]} {set code [dict get $keyjson Code]; set message [dict get $keyjson Message]; putquick "privmsg $c :\0034ERROR\:\003 $code \0034-\003 $message"; return}
 if {![dict exists [lindex $keyjson 0] Key]} {putquick "privmsg $c :\0034ERROR\:\003 Not Found"; return} else {set Key [dict get [lindex $keyjson 0] Key]};
 catch {exec curl -X GET --connect-timeout 5 --max-time 60 --retry 5 --retry-delay 2 --retry-max-time 30 -s -A $::useragent https://dataservice.accuweather.com/currentconditions/v1/$Key?apikey=$::apikey&language=id&details=true 2>/dev/null} accuwtdata; set accuwtjson [json::json2dict $accuwtdata];
 catch {exec curl -X GET --connect-timeout 5 --max-time 60 --retry 5 --retry-delay 2 --retry-max-time 30 -s -A $::useragent https://dataservice.accuweather.com/forecasts/v1/daily/5day/$Key?apikey=$::apikey&language=id&details=true&metric=true 2>/dev/null} forecastdata; set forecastjson [json::json2dict $forecastdata];
 foreach key {LocalizedName AdministrativeArea Country GeoPosition TimeZone} {set $key [dict get [lindex $keyjson 0] $key]};
 foreach accu {EpochTime Temperature RealFeelTemperature WeatherText Visibility Wind Pressure PressureTendency CloudCover Ceiling RelativeHumidity DewPoint UVIndex UVIndexText Link} {set $accu [dict get [lindex $accuwtjson 0] $accu]};
 set State [dict get $AdministrativeArea LocalizedName]; set Country [dict get $Country ID];
 set lati [dict get $GeoPosition Latitude]; set longi [dict get $GeoPosition Longitude]; set waktuzona [dict get $TimeZone Name];
 set temp [dict get $Temperature Metric Value]; set tempf [dict get $RealFeelTemperature Metric Value]; 
 set visib [dict get $Visibility Metric Value]; set Wind [dict get $Wind Speed Metric Value]; set pres [dict get $Pressure Metric Value];
 set presten [dict get $PressureTendency LocalizedText]; set ceiling [dict get $Ceiling Metric Value]; set dewpoint [dict get $DewPoint Metric Value];
 set DailyForecasts [dict get $forecastjson DailyForecasts]; set sunrise [dict get [lindex $DailyForecasts 0] Sun EpochRise]; set sunset [dict get [lindex $DailyForecasts 0] Sun EpochSet];
 set moonrise [dict get [lindex $DailyForecasts 0] Moon EpochRise]; set moonset [dict get [lindex $DailyForecasts 0] Moon EpochSet]; set moonage [dict get [lindex $DailyForecasts 0] Moon Age];
 if {$presten == "Naik"} {set presten "\u2191"}; if {$presten == "Turun"} {set presten "\u2193"}; if {$presten == "Tetap"} {set presten "\u2194"}
 set update [clock format $EpochTime -format "%d-%b-%Y %H:%M %Z" -timezone :$waktuzona]; set temp [expr {round($temp)}]; set tempf [expr {round($tempf)}]; set visib [expr {round($visib)}]; set Wind [expr {double(round(10000*$Wind)/3600)/10}]; set pres [expr {round($pres)}]; set ceiling [expr {double(round(10*($ceiling/1000)))/10}]; set dewpoint [expr {round($dewpoint)}]
 set sunrise [clock format $sunrise -format "%H:%M %Z" -timezone :$waktuzona]; set sunset [clock format $sunset -format "%H:%M %Z" -timezone :$waktuzona]; if {$moonrise == "null"} {set moonrise "N/A"} else {set moonrise [clock format $moonrise -format "%H:%M %Z" -timezone :$waktuzona]}; if {$moonset == "null"} {set moonset "N/A"} else {set moonset [clock format $moonset -format "%H:%M %Z" -timezone :$waktuzona]}
 putquick "privmsg $c :\00353\037Info Cuaca:\037\003 $LocalizedName, $State, $Country \0034-\003 [capitalize $WeatherText] \0034-\003 $temp\u00b0\C ($tempf\u00b0\C) \0034-\003 \037Updated:\037 $update"
 putquick "privmsg $c :\037Awan:\037 $CloudCover\% \0034-\003 \037Ketinggian Awan:\037 $ceiling\km \0034-\003 \037Angin:\037 $Wind\m/s \0034-\003 \037UV Index:\037 $UVIndexText \($UVIndex\) \0034-\003 \037Tekanan:\037 $presten $pres\hPa \0034-\003 \037Kelembapan:\037 $RelativeHumidity\% \0034-\003 \037Titik Embun:\037 $dewpoint\u00b0\C"
 putquick "privmsg $c :\037Sunrise:\037 $sunrise \0034-\003 \037Sunset:\037 $sunset \0034-\003 \037Moonrise:\037 $moonrise \0034-\003 \037Moonset:\037 $moonset \0034-\003 \037Moon-age:\037 $moonage hari"
# putquick "privmsg $c :\037$Link\037"
 array set daymap {Monday Senin Tuesday Selasa Wednesday Rabu Thursday Kamis Friday Jumat Saturday Sabtu Sunday Minggu}
 for {set i 1} {$i < 3 && $i < [llength $DailyForecasts]} {incr i} {
  set forecast [lindex $DailyForecasts $i]; set waktu [dict get $forecast EpochDate];
  set dayname [clock format $waktu -format {%A}]; set namahari $daymap($dayname);
  set siang [dict get $forecast Day LongPhrase]; set malam [dict get $forecast Night LongPhrase];
  lappend result "\[$namahari\, Siang: $siang \00304-\003 Malam: $malam\]"  
 }
 set output [join $result " \002\00304\u2014\003\002 "]; putquick "privmsg $c :$output"
}
putlog "+++ AccuWeather TCL Loaded..."
