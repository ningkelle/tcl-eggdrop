##### DNS List
## .dns <ip/host> | .mx <domain>
## Data dari API ningkelle.id (action=dnslist), ganti apikey di bawah.
## Minta apikey gratis: https://ningkelle.id/contact/
## .chanset <#channel> +dnslist
## butuh serbaserbiserbu.tcl (antiflood, formattedTXT, useragent)
set apikey "nk_xxxxxxxx"
setudef flag dnslist
bind pub - .dns pub:dnslist
bind pub - .mx pub:mxlist
proc pub:dnslist {n u h c t} {
 if {![channel get $c dnslist]} {return}; if {[antiflood]} {putquick "notice $n :pelan pelan pak sopir!"; return}
 set host [string tolower [lindex [formattedTXT $t] 0]]; if {$host == ""} {putquick "privmsg $c :.dns <ip/host>"; return}
 set q [http::formatQuery action dnslist target $host]
 catch {exec curl -A $::useragent -H "X-API-Key: $::apikey" --connect-timeout 5 -m 30 --retry 3 --retry-delay 2 -L -4 -s "https://ningkelle.id/tools/api.php?$q" 2>/dev/null} apidata
 if {[catch {set apijson [json::json2dict $apidata]}] || ![dict exists $apijson status]} {putquick "PRIVMSG $c :$host \00304\u00bb\003 \(DNS error\)"; return}
 if {[dict get $apijson status] ne "success"} {
  set msg [dict get $apijson message]
  if {[string match "*NXDOMAIN*" $msg]} {putquick "PRIVMSG $c :$host \00304\u00bb\003 \(NXDOMAIN\)"} elseif {[string match "*SERVFAIL*" $msg]} {putquick "PRIVMSG $c :$host \00304\u00bb\003 \(SERVFAIL\)"} elseif {[string match "*REFUSED*" $msg]} {putquick "PRIVMSG $c :$host \00304\u00bb\003 \(REFUSED\)"} elseif {[string match "*timed out*" $msg]} {putquick "PRIVMSG $c :$host \00304\u00bb\003 \(timed out\)"} else {putquick "PRIVMSG $c :$host \00304\u00bb\003 Address not found"}
  return
 }
 set d [dict get $apijson data]
 if {[dict exists $d type] && [dict get $d type] eq "PTR"} {putquick "PRIVMSG $c :$host \00304\u00bb\003 [lindex [dict get $d records] 0]"; return}
 set found 0
 foreach line [dict get $d records] {
  set type [dict get $line type]; set value [dict get $line value]
  if {$type eq "CNAME"} {putquick "PRIVMSG $c :$host is an alias for $value"; set found 1}
  if {$type eq "A" || $type eq "AAAA"} {putquick "PRIVMSG $c :$host \00304\u00bb\003 $value"; set found 1}
 }
 if {!$found} {putquick "privmsg $c :$host \00304\u00bb\003 Address not found"}
}
proc pub:mxlist {n u h c t} {
 if {![channel get $c dnslist]} {return}; if {[antiflood]} {putquick "notice $n :pelan pelan pak sopir!"; return}
 set mx [string tolower [lindex [formattedTXT $t] 0]]; if {$mx == ""} {putquick "privmsg $c :.mx <domain>"; return}
 set q [http::formatQuery action dnslist target $mx]
 catch {exec curl -A $::useragent -H "X-API-Key: $::apikey" --connect-timeout 5 -m 30 --retry 3 --retry-delay 2 -L -4 -s "https://ningkelle.id/tools/api.php?$q" 2>/dev/null} apidata
 if {[catch {set apijson [json::json2dict $apidata]}] || ![dict exists $apijson status]} {putquick "PRIVMSG $c :$mx \00304\u00bb\003 \(DNS error\)"; return}
 if {[dict get $apijson status] ne "success"} {
  set msg [dict get $apijson message]
  if {[string match "*NXDOMAIN*" $msg]} {putquick "PRIVMSG $c :$mx \00304\u00bb\003 \(NXDOMAIN\)"} elseif {[string match "*SERVFAIL*" $msg]} {putquick "PRIVMSG $c :$mx \00304\u00bb\003 \(SERVFAIL\)"} elseif {[string match "*REFUSED*" $msg]} {putquick "PRIVMSG $c :$mx \00304\u00bb\003 \(REFUSED\)"} elseif {[string match "*timed out*" $msg]} {putquick "PRIVMSG $c :$mx \00304\u00bb\003 \(timed out\)"} else {putquick "PRIVMSG $c :$mx \00304\u00bb\003 Address not found"}
  return
 }
 set found 0
 foreach line [dict get $apijson data records] {
  if {[dict get $line type] eq "MX"} {putquick "PRIVMSG $c :$mx mail is handled by [dict get $line priority] [dict get $line value]"; set found 1}
 }
 if {!$found} {putquick "privmsg $c :$mx \00304\u00bb\003 Address not found"}
}
putlog "+++ DNS TCL Loaded..."
