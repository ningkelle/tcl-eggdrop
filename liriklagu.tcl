##### Lirik Lagu
## .lirik <judul lagu>
## Data dari API ningkelle.id (action=lirik), ganti apikey di bawah.
## Minta apikey gratis: https://ningkelle.id/contact/
## butuh serbaserbiserbu.tcl (antiflood, formattedTXT, useragent)
set apikey "nk_xxxxxxxx"
setudef flag lirik
bind pub - .lirik pub:lirik
proc pub:lirik {n u h c t} {
 if {![channel get $c lirik]} {return}; if {[antiflood]} {putquick "notice $n :pelan pelan pak sopir!"; return}
 set t [formattedTXT $t]; if {$t == ""} {putquick "privmsg $c :.lirik <judul lagu>"; return}
 set q [http::formatQuery action lirik q $t]
 catch {exec curl -A $::useragent -H "X-API-Key: $::apikey" --connect-timeout 5 -m 30 --retry 3 --retry-delay 2 -L -4 -s "https://ningkelle.id/tools/api.php?$q" 2>/dev/null} apidata
 if {[catch {set apijson [json::json2dict $apidata]}]} {putquick "privmsg $c :Lirik tidak ketemu: $t"; return}
 if {![dict exists $apijson status] || [dict get $apijson status] ne "success"} {putquick "privmsg $c :Lirik tidak ketemu: $t"; return}
 set d [dict get $apijson data]
 set artistName [dict get $d artist]; set trackName [dict get $d track]
 if {[dict get $d instrumental] eq "true" || [dict get $d instrumental] eq "1"} {putquick "privmsg $c :\037\00353Lirik Lagu:\003\037 $trackName \0034-\003 \002$artistName\002 \0034-\003 (instrumental, tidak ada lirik)"; return}
 set lyrics [dict get $d lyrics]
 putquick "privmsg $c :\037\00353Lirik Lagu:\003\037 $trackName \0034-\003 \002$artistName\002"
 foreach line [split $lyrics "\n"] {
  regexp -all {\[(.*?)\]} $line "" verse;
  if {[info exists verse]} {
   regsub -all {\[.*?\]} $line "\00363\[$verse\]\003" line
  };
  putquick "privmsg $c :$line"
 }
}
putlog "+++ Lirik Lagu TCL Loaded..."
