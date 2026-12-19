##### SSL Checker
## .ssl <ip/domain/host> <port>
## Data dari API ningkelle.id (action=sslcek), ganti apikey di bawah.
## Minta apikey gratis: https://ningkelle.id/contact/
## .chanset <#channel> +ssl
## butuh serbaserbiserbu.tcl (antiflood, formattedTXT, useragent)
set apikey "nk_xxxxxxxx"
setudef flag ssl
bind pub - .ssl pub:ssl
proc pub:ssl {n u h c t} {
 if {![channel get $c ssl]} {return}; if {[antiflood]} {putquick "notice $n :pelan pelan pak sopir!"; return}
 set t [formattedTXT $t]; if {$t == ""} {putquick "privmsg $c :Usage: .ssl <ip/domain/host> <port>"; return}
 set sslhost [lindex $t 0]; set sslport [lindex $t 1]; if {$sslport == ""} {set sslport 443}
 set q [http::formatQuery action sslcek host $sslhost port $sslport]
 catch {exec curl -A $::useragent -H "X-API-Key: $::apikey" --connect-timeout 5 -m 30 --retry 3 --retry-delay 2 -L -4 -s "https://ningkelle.id/tools/api.php?$q" 2>/dev/null} apidata
 if {[catch {set apijson [json::json2dict $apidata]}] || ![dict exists $apijson status]} {putquick "privmsg $c :$sslhost port $sslport \00304\u00bb\003 Error!"; return}
 if {[dict get $apijson status] ne "success"} {putquick "privmsg $c :$sslhost port $sslport \00304\u00bb\003 Error! ([dict get $apijson message])"; return}
 set d [dict get $apijson data]
 putquick "privmsg $c :\037Subject\037 \00304\u00bb\003 [dict get $d subject]"
 set sans [dict get $d sans]
 if {[llength $sans]} {putquick "privmsg $c :\037SANs\037 \00304\u00bb\003 [join $sans ", "]"}
 putquick "privmsg $c :\037Issuer\037 \00304\u00bb\003 [dict get $d issuer]"
 set from [clock format [clock scan [dict get $d valid_from] -format {%Y-%m-%d %H:%M:%S}] -format {%d-%b-%Y}]
 set to [clock format [clock scan [dict get $d valid_to] -format {%Y-%m-%d %H:%M:%S}] -format {%d-%b-%Y}]
 putquick "privmsg $c :\037Validity\037 \00304\u00bb\003 $from \002\00304\u2014\003\002 $to"
}
putlog "+++ SSL Checker TCL Loaded..."
