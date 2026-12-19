##### Domain Whois
## .dwhois <domain>
## Data dari API ningkelle.id (action=dwhois), ganti apikey di bawah.
## Minta apikey gratis: https://ningkelle.id/contact/
set apikey "nk_xxxxxxxx"
## .chanset <#channel> +dwhois
## butuh serbaserbiserbu.tcl (antiflood, formattedTXT)
setudef flag dwhois
bind pub - .dwhois pub:dwhoisAPI
proc pub:dwhoisAPI {n u h c t} {
 if {![channel get $c dwhois]} {return}; if {[antiflood]} {putquick "notice $n :pelan pelan pak sopir!"; return}
 set t [lindex [formattedTXT $t] 0]; if {$t == ""} {putquick "privmsg $c :Usage: .dwhois <domain>"; return}
 if {[catch {set dwhoisurl [http::geturl https://ningkelle.id/tools/api.php?action=dwhois&domain=$t -headers [list X-API-Key $::apikey] -timeout 30000]} error]} {putquick "privmsg $c :\0034ERROR:\003 $error"; return}
 set dwhoisdata [http::data $dwhoisurl]; set response [json::json2dict $dwhoisdata]; http::cleanup $dwhoisurl
 if {[dict get $response status] == "error"} {putquick "PRIVMSG $c :$t \00304\u00bb\003 [dict get $response message]"; return}
 set data [dict get $response data]; foreach var {domain registrar created updated expired dnssec ns} {set $var [dict get $data $var]}
 putquick "PRIVMSG $c :\037Domain\037 \00304\u00bb\003 $domain ($created)"
 putquick "PRIVMSG $c :\037Registrar\037 \00304\u00bb\003 $registrar"
 putquick "PRIVMSG $c :\037Updated\037 \00304\u00bb\003 $updated \002\00304\u2014\003\002 $expired"
 putquick "PRIVMSG $c :\037DNSSEC\037 \00304\u00bb\003 $dnssec"
 foreach line $ns {putquick "PRIVMSG $c :\037NS\037 \00304\u00bb\003 $line"}
}
putlog "+++ Domain Whois TCL Loaded..."
