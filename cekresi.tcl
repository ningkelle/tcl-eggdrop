##### Cek Resi
## .cekresi <code.kurir> <no.resi>
## apikey BinderByte dari https://api.binderbyte.com, ganti di bawah.
## .chanset <#channel> +cekresi
## butuh serbaserbiserbu.tcl (antiflood, formattedTXT)
set apicekresi "1234567890ABCDEFGHIJKLMNOPQRSTUVWQYZ"
setudef flag cekresi
bind pub - .cekresi pub:cekresi
proc pub:cekresi {n u h c t} {
 if {![channel get $c cekresi]} {return}; if {[antiflood]} {putquick "notice $n :pelan pelan pak sopir!"; return}
 set t [formattedTXT $t]; set kurir [string tolower [lindex $t 0]]; set noresi [lindex $t 1]
 if {$t == ""} {
  putquick "privmsg $c :.cekresi <code.kurir> <no.resi> \0034»\003 status pengiriman";
  putquick "privmsg $c :.cekresi all/kurir \0034»\003 jasa kurir yang tersedia";
  putquick "privmsg $c :.cekresi tarif/harga <code.kurir> <kota.asal> <kota.tujuan> <berat/kg> \0034»\003 cek tarif";
  return
 }
 if {$kurir == "all" || $kurir == "kurir"} {pub:kurir $n $c $t; return}
 if {$kurir == "tarif" || $kurir == "harga"} {pub:cektarif $n $c $t; return}
 catch {exec curl --connect-timeout 5 -X GET https://api.binderbyte.com/v1/track?api_key=$::apicekresi&courier=$kurir&awb=$noresi} cekresidata; set response [json::json2dict $cekresidata]
 regexp -all -nocase {\{\"status\"} $cekresidata "" status; if {![info exists status]} {putquick "privmsg $c :\0034ERROR:\003 tidak tersedia"; return}
 if {[dict get $response status] != "200"} {putquick "privmsg $c :\0034ERROR:\003 [dict get $response message]"; return 0}
 set data [dict get $response data summary]; foreach inforesi {awb courier service status date desc amount weight} {set $inforesi [dict get $data $inforesi]}
 set detail [dict get $response data detail]; foreach detailresi {origin destination shipper receiver} {set $detailresi [dict get $detail $detailresi]}
 set history [dict get $response data history]; foreach line $history {set date [dict get $line date]; set date [clock scan $date -format {%Y-%m-%d %H:%M:%S} -timezone :UTC]
 set date [clock format $date -format {%d-%b-%Y %H:%M} -timezone :UTC]
 set descs [dict get $line desc] ; set loca [dict get $line location] ; set item "\n$date \0034-\003 $descs \0034-\003 $loca" ; append result $item}
 putquick "privmsg $c :\037CekResi:\037 \00359$awb\003 \0034»»\003 $courier \0034-\003 $service \0034-\003 $status \0034-\003 $desc \0034-\003 $amount \0034-\003 $weight \0034-\003 $origin \0034-\003 $destination \0034-\003 $shipper \0034-\003 $receiver"
 foreach output [split $result "\n"] {putquick "privmsg $c :$output"}
}
proc pub:kurir {n c t} {
 if {[catch {set kurirpage [http::geturl "https://api.binderbyte.com/v1/list_courier?api_key=$::apicekresi" -timeout 30000]} error]} {putquick "privmsg $c :\0034ERROR:\003 $error" ; return}
 set kurirdata [http::data $kurirpage] ; set response [json::json2dict $kurirdata] ; http::cleanup $kurirpage
 foreach line $response {set code [dict get $line code] ; set descr [dict get $line description] ; set item "\n$descr \0034»»\003 $code" ; append result $item}
 foreach output [split $result "\n"] {putquick "privmsg $c :$output"}
}
proc tarif:lokasi {nama} {
 # cari id lokasi, hasilnya di-cache biar hemat kuota
 set cachefile "scripts/cache-lokasi.json"
 set cache {}
 if {[file exists $cachefile]} {
  set f [open $cachefile r]; set raw [read $f]; close $f
  catch {set cache [json::json2dict $raw]}
 }
 set kunci [string tolower $nama]
 if {[dict exists $cache $kunci]} {return [dict get $cache $kunci]}
 set q [http::formatQuery api_key $::apicekresi search $nama]
 if {[catch {exec curl --connect-timeout 5 -m 30 -s -A $::useragent "https://api.binderbyte.com/v1/locations?$q" 2>/dev/null} data]} {return ""}
 if {[catch {json::json2dict $data} resp]} {return ""}
 if {![dict exists $resp data] || [llength [dict get $resp data]] == 0} {return ""}
 set hasil [lindex [dict get $resp data] 0]
 dict set cache $kunci $hasil
 catch {
  set f [open $cachefile w]
  puts $f [json::dict2json $cache]
  close $f
 }
 return $hasil
}

proc pub:cektarif {n c t} {
 set t [formattedTXT $t]; set kurir [string tolower [lindex $t 1]]; set ori [lindex $t 2]; set desti [lindex $t 3]; set berat [lindex $t 4];
 if {$desti == ""} {putquick "privmsg $c :.cekresi tarif <code.kurir> <kota.asal> <kota.tujuan> <berat/kg>"; return}
 if {$berat != ""} {
  if {![regexp {^[0-9]} $berat]} {putquick "privmsg $c :\0034ERROR:\003 format salah. Contoh: .cekresi tarif jne jakarta surabaya 5"; return}
  if {[regexp {[,]} $berat]} {putquick "privmsg $c :\0034ERROR:\003 format salah. Contoh: .cekresi tarif jne jakarta surabaya 5.5"; return}
 } else {set berat "1"}
 set asal [tarif:lokasi $ori]
 set tujuan [tarif:lokasi $desti]
 if {$asal eq ""} {putquick "privmsg $c :\0034ERROR:\003 lokasi asal tidak ketemu"; return}
 if {$tujuan eq ""} {putquick "privmsg $c :\0034ERROR:\003 lokasi tujuan tidak ketemu"; return}
 set q [http::formatQuery api_key $::apicekresi courier $kurir origin [dict get $asal id] destination [dict get $tujuan id] weight $berat]
 catch {exec curl --connect-timeout 5 -m 60 -s -A $::useragent "https://api.binderbyte.com/v1/cost?$q" 2>/dev/null} cektarifdata
 if {[catch {json::json2dict $cektarifdata} response]} {putquick "privmsg $c :\0034ERROR:\003 tidak tersedia"; return}
 if {![dict exists $response code] || [dict get $response code] != "200"} {
  set pesan "tidak tersedia"
  catch {set pesan [dict get $response message]}
  putquick "privmsg $c :\0034ERROR:\003 $pesan"; return
 }
 set result ""
 foreach hasil [dict get $response data results] {
  foreach line [dict get $hasil costs] {
   set item "\n[dict get $line name] \0034-\003 [dict get $line service] \0034-\003 [dict get $line type] \0034-\003 Rp [commify [dict get $line price]] \0034-\003 [dict get $line estimated]"
   append result $item
  }
 }
 if {$result eq ""} {putquick "privmsg $c :\0034ERROR:\003 tidak ada layanan untuk rute itu"; return}
 putquick "privmsg $c :\00353\037CekTarif:\037\003 \0034[dict get $asal label]\003 \002\u21d2\002 \00359[dict get $tujuan label]\003 \0034-\003 \037Berat:\037 $berat kg"
 foreach output [split $result "\n"] {if {$output ne ""} {putquick "privmsg $c :$output"}}
}
putlog "+++ CekResi TCL Loaded..."
