##### IP Info
## .ip <ip/host/nick>
## Data dari API ningkelle.id (action=ipcek), ganti apikey di bawah.
## Minta apikey gratis: https://ningkelle.id/contact/
## butuh serbaserbiserbu.tcl (antiflood, formattedTXT, useragent)
set apikey "nk_xxxxxxxx"
setudef flag ipapi
set cmds ". ! ` -"
foreach cmd $cmds {bind pub - ${cmd}ip pub:ipapi}
proc pub:ipapi {n u h c t} {
 if {![channel get $c ipapi]} {return}; if {[antiflood]} {putquick "notice $n :pelan pelan pak sopir!"; return}
 set t [lindex [formattedTXT $t] 0]; if {$t == ""} {putquick "privmsg $c :Usage: .ip <ip/host>"; return};
 if {[onchan $t $c] || (![string match *.* $t] && ![string match *:* $t])} {check:nick $n $c $t; return}
 check:domain $n $c $t; return
}
proc check:nick {n c t} {set ::ipchan $c; set ::ipnick $n; putquick "USERHOST $t"; bind RAW - 302 check:nick:host;}
proc check:nick:host {from key args} {
 set c $::ipchan; set n $::ipnick; set raw_str [lindex $args 0]; set u [lindex $raw_str 1]; unbind RAW - 302 check:nick:host; 
 set u [string trimleft $u :]; if {$u == "" || [string length $u] < 5} {putquick "privmsg $c :Ga ada nicknya"; return}
 set host [lindex [split $u @] 1]; check:domain $n $c $host;
}
proc check:domain {n c t} {
 array set ip_list {}; set index 0
 set is_ipv4 [regexp {^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$} $t]; set is_ipv6 [regexp {:} $t]
 if {$is_ipv4 || $is_ipv6} {set ip_list(0) $t; incr index} else {
  if {[catch {exec host $t} dnslist]} {putquick "privmsg $c :\0034ERROR:\003 $t \00304\u00bb\003 Gjls"; return}
  foreach line [split $dnslist "\n"] {
   if {[regexp {has address ([0-9]+\.[0-9]+\.[0-9]+\.[0-9]+)} $line x ip]} {set ip_list($index) $ip; incr index
   } elseif {[regexp {has IPv6 address ([a-fA-F0-9:]+)} $line x ip]} {set ip_list($index) $ip; incr index}
  }
 }
 if {$index == 0} {putquick "privmsg $c :\0034ERROR:\003 $t \00304\u00bb\003 Gjls"; return}
 for {set i 0} {$i < $index} {incr i} {set t $ip_list($i); ipapi:whois $n $c $t}
}
proc ipapi:whois {n c t} {
 set q [http::formatQuery action ipcek target $t]
 catch {exec curl -A $::useragent -H "X-API-Key: $::apikey" --connect-timeout 5 -m 30 --retry 3 --retry-delay 2 -L -4 -s "https://ningkelle.id/tools/api.php?$q" 2>/dev/null} apidata
 if {[catch {set apijson [json::json2dict $apidata]}]} {putquick "privmsg $c :\0034ERROR:\003 gagal baca API ipcek"; return}
 if {![dict exists $apijson status] || [dict get $apijson status] ne "success"} {
  set errmsg "gagal ambil data IP dari API"
  if {[dict exists $apijson message] && [dict get $apijson message] ne ""} {set errmsg [dict get $apijson message]}
  putquick "privmsg $c :\0034ERROR:\003 $errmsg"; return
 }
 set d [dict get $apijson data]
 if {![dict exists $d geodata] || [llength [dict get $d geodata]] == 0} {putquick "privmsg $c :\0034ERROR:\003 tidak ada data IP"; return}
 set g [lindex [dict get $d geodata] 0]
 foreach var {query country countryCode region regionName city zip isp org asname net_speed usage_type} {
  if {[dict exists $g $var]} {set $var [dict get $g $var]} else {set $var ""}
 }
 if {$country == ""} {pub:geoip $n $c $t; return}
 if {$usage_type eq "(RSV) Reserved"} {putquick "PRIVMSG $c :$query \00304\u00bb\003 $isp"; return}
 set ns ""
 if {$net_speed ne ""} {set ns " \0034-\003 $net_speed"}
 if {$zip == "" && $org == ""} {putquick "PRIVMSG $c :$query \00304\u00bb\003 $isp ($asname)$ns \0034-\003 $city \0034-\003 $regionName \0034-\003 $country"; return}
 if {$zip == ""} {putquick "PRIVMSG $c :$query \00304\u00bb\003 $isp ($org)$ns \0034-\003 $city \0034-\003 $regionName \0034-\003 $country"; return}
 if {$org == ""} {putquick "PRIVMSG $c :$query \00304\u00bb\003 $isp ($asname)$ns \0034-\003 $city \0034-\003 $regionName \0034-\003 $zip \0034-\003 $country"; return}
 putquick "PRIVMSG $c :$query \00304\u00bb\003 $isp ($org)$ns \0034-\003 $city \0034-\003 $regionName \0034-\003 $zip \0034-\003 $country"
}
proc pub:geoip {n c t} {
 set ip [lindex [formattedTXT $t] 0]
 putquick "privmsg $c :[geoip:whois $ip]"
 return 0
}
proc geoip:whois {ip} {
 catch {exec whois $ip} ipres
 foreach line [split $ipres "\n"] {
  if {[string index $line 0]!="#" && [string index $line 0]!="%"} {
   if {[string match -nocase *netname:* $line]} {regexp -nocase {netname:(.*)} $line x netname}
   if {[string match -nocase *owner-c:* $line]} {regexp -nocase {owner-c:(.*)} $line x netname}
   if {[string match -nocase *descr:* $line]} {regexp -nocase {descr:(.*)} $line x orgname}
   if {[string match -nocase *orgname:* $line]} {regexp -nocase {orgname:(.*)} $line x orgname}
   if {[string match -nocase *owner:* $line]} {regexp -nocase {owner:(.*)} $line x orgname}
   if {[string match -nocase *inetnum:* $line]} {regexp -nocase {inetnum:(.*)} $line x range}
   if {[string match -nocase *inet6num:* $line]} {regexp -nocase {inet6num:(.*)} $line x range}
   if {[string match -nocase *netrange:* $line]} {regexp -nocase {netrange:(.*)} $line x range}
   if {[string match -nocase *custname:* $line]} {regexp -nocase {custname:(.*)} $line x custname}
   if {[string match -nocase *city:* $line]} {regexp -nocase {city:(.*)} $line x city}
   if {[string match -nocase *stateprov:* $line]} {regexp -nocase {stateprov:(.*)} $line x stateprov}
   if {[string match -nocase *postalcode:* $line]} {regexp -nocase {postalcode:(.*)} $line x postalcode}
   if {[string match -nocase *country:* $line]} {regexp -nocase {country:(.*)} $line x country}
  }
 }
 if {![info exists orgname]} {return "$ip \00304\u00bb\003 Invalid IP address"}
 return "$ip \00304\u00bb\003 [string trim $range] - [string trim $netname] \([string trim $orgname]\) - [string trim $country]"
}
putlog "+++ IP Info TCL Loaded..."
