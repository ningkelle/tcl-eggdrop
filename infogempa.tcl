##### Info Gempa BMKG
## .gempa
## Data dari API ningkelle.id (action=gempa), ganti apikey di bawah.
## Minta apikey gratis: https://ningkelle.id/contact/
set apikey "nk_xxxxxxxx"
setudef flag weather
bind pub - .gempa pub:gempa
proc pub:gempa {n u h c t} {
 if {![channel get $c weather]} {return}; if {[antiflood]} {putquick "notice $n :pelan pelan pak sopir!"; return}
 if {[catch {set gempaurl [http::geturl https://ningkelle.id/tools/api.php?action=gempa -headers [list X-API-Key $::apikey] -timeout 10000]} error]} {putquick "privmsg $c :\0034ERROR:\003 $error"; return}
 set response [json::json2dict [http::data $gempaurl]]; http::cleanup $gempaurl
 if {[dict get $response status] == "error"} {putquick "privmsg $c :\0034ERROR:\003 [dict get $response message]"; return}
 set gempa [dict get $response data]; foreach data {tanggal jam coordinates lintang bujur magnitude kedalaman wilayah potensi dirasakan shakemap} {set $data [dict get $gempa $data]}
 putquick "privmsg $c :\00353\037Info Gempa BMKG:\037\003 $tanggal $jam \0034-\003 $potensi"
 putquick "privmsg $c :\037Lokasi:\037 $wilayah \0034-\003 \037https://google.com/maps?q=$coordinates\037 \0034-\003 $dirasakan"
 putquick "privmsg $c :\037Skala:\037 $magnitude Magnitudo \0034-\003 \037Kedalaman:\037 $kedalaman \0034-\003 \037https://static.bmkg.go.id/$shakemap\037"
}
putlog "+++ Info Gempa BMKG TCL Loaded..."
