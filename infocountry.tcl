##### Info Country
## .co <kode-negara>
## Data dari API ningkelle.id (action=country), ganti apikey di bawah.
## Minta apikey gratis: https://ningkelle.id/contact/
set apikey "nk_xxxxxxxx"
setudef flag country
bind pub - .co pub:country
bind pub - .country pub:country
proc pub:country {n u h c t} {
 if {![channel get $c country]} {return}; if {[antiflood]} {putquick "notice $n :pelan pelan pak sopir!"; return}
 set t [lindex [formattedTXT $t] 0]; if {$t == ""} {putquick "privmsg $c :Usage: .co <kode-negara>"; return}
 if {[catch {set countrypage [http::geturl https://ningkelle.id/tools/api.php?action=country&code=$t -headers [list X-API-Key $::apikey] -timeout 30000]} error]} {putquick "privmsg $c :\0034ERROR:\003 $error"; return}
 set response [json::json2dict [http::data $countrypage]]; http::cleanup $countrypage
 if {[dict get $response status] == "error"} {putquick "PRIVMSG $c :[string toupper $t] \00304\u00bb\003 [dict get $response message]"; return}
 set data [dict get $response data]
 foreach var {code common official capital currency_code currency_name} {set $var [dict get $data $var]}
 putquick "PRIVMSG $c :$code \00304\u00bb\003 $common \($official\) \0034-\003 \037Ibukota:\037 [join $capital ", "] \0034-\003 \037Mata Uang:\037 $currency_name \($currency_code\)"
}
putlog "+++ Info Country TCL Loaded..."
