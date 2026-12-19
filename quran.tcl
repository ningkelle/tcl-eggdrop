# quran.tcl - .quran <surah> [ayat] / all / cari <kata> / random / tafsir <surah> <ayat>
# butuh serbaserbiserbu.tcl (antiflood, formattedTXT, newline, commify)
# aktifin per channel: .chanset #channel +islam
# apikey gratis: https://ningkelle.id/contact/
set apikey "nk_xxxxxxxx"
setudef flag islam
bind pub - .quran pub:quran

proc pub:quran {n u h c t} {
 if {![channel get $c islam]} {return}; if {[antiflood $h]} {putquick "notice $n :pelan pelan pak sopir!"; return}
 set t [formattedTXT $t]; set surah [lindex $t 0]; set ayah [lindex $t 1];
 if {$t == ""} {
  putquick "privmsg $c :.quran <no.surah> \00304»\003 informasi tentang Surah"
  putquick "privmsg $c :.quran <no.surah> <no.ayat> \00304»\003 informasi tentang Ayat dan terjemahannya"
  putquick "privmsg $c :.quran all/surah \00304»\003 daftar seluruh Surah dalam Quran"
  putquick "privmsg $c :.quran cari/search <keyword> \00304»\003 untuk mencari kata dalam Quran"
  putquick "privmsg $c :.quran random \00304»\003 menampilkan ayat Quran secara random/acak"
  putquick "privmsg $c :.quran tafsir <no.surah> <no.ayat> \00304»\003 Tafsir Kemenag, Tafsir Quraish Shihab dan Tafsir Jalalayn"
  return
 }
 if {$surah == "all" || $surah == "surah"} {all:surah $n $c $t; return};
 if {$surah == "tafsir"} {quran:tafsir $n $c $t; return};
 if {$surah == "cari" || $surah == "search"} {cari:ayat $n $c $t; return};
 if {$surah == "random"} {ayat:random $n $c $t; return};
 if {$ayah == ""} {info:surah $n $c $t; return};
 catch {exec curl -A $::useragent -H "X-API-Key: $::apikey" -s --connect-timeout 5 --max-time 30 "https://ningkelle.id/tools/api.php?action=quran&surah=$surah&ayat=$ayah" 2>/dev/null} data
 if {[catch {json::json2dict $data} json] || [dict get $json status] ne "success"} {putquick "privmsg $c :\0034ERROR:\003 ayat tidak ditemukan"; return}
 set d [dict get $json data]
 set number [commify [dict get $d number_in_quran]]; set juz [dict get $d juz]; set page [dict get $d page]
 set textlatin [newline [dict get $d latin]]; set audio [dict get $d audio]; set trans [dict get $d translation]
 regsub -all "\"" $trans "''" trans; set trans [newline $trans];
 putquick "privmsg $c :Ayat ke \002$number\002 dari \002\00353[commify 6236]\003\002 ayat Quran \0034-\003 Juz ke \002$juz\002 \0034-\003 Hal. \002$page\002"
 putquick "privmsg $c :\037\00353Latin:\003\037"; foreach line $textlatin {if {$line != ""} {putquick "privmsg $c :$line"}}
 putquick "privmsg $c :\037\00353Audio:\003\037 \037$audio\037"
 putquick "privmsg $c :\037\00353Terjemahan:\003\037"; foreach line $trans {if {$line != ""} {putquick "privmsg $c :$line"}}
}
proc quran:tafsir {n c t} {
 set t [formattedTXT $t]; set surah [lindex $t 1]; set ayah [lindex $t 2]; if {$ayah == ""} {putquick "privmsg $c :.quran tafsir <no.surah> <no.ayat>"; return}
 catch {exec curl -A $::useragent -H "X-API-Key: $::apikey" -s --connect-timeout 5 --max-time 30 "https://ningkelle.id/tools/api.php?action=quran&mode=tafsir&surah=$surah&ayat=$ayah" 2>/dev/null} data
 if {[catch {json::json2dict $data} json] || [dict get $json status] ne "success"} {putquick "privmsg $c :\0034ERROR:\003 tafsir tidak ditemukan"; return}
 set tafsir [dict get $json data tafsir]; regsub -all "\"" $tafsir "''" tafsir; set tafsir [newline $tafsir]
 putquick "privmsg $c :\037\00353Tafsir:\003\037"; foreach line $tafsir {if {$line != ""} {putquick "privmsg $c :$line"}}
}
proc info:surah {n c t} {
 set surah [lindex [formattedTXT $t] 0]
 catch {exec curl -A $::useragent -H "X-API-Key: $::apikey" -s --connect-timeout 5 --max-time 30 "https://ningkelle.id/tools/api.php?action=quran&surah=$surah" 2>/dev/null} data
 if {[catch {json::json2dict $data} json] || [dict get $json status] ne "success"} {putquick "privmsg $c :\0034ERROR:\003 surah tidak ditemukan"; return}
 set d [dict get $json data]
 foreach var {nomor namaLatin jumlahAyat tempatTurun arti deskripsi audio} {set $var [dict get $d $var]}
 regsub -all "\"" $deskripsi "''" deskripsi; regsub -all "<i>" $deskripsi "" deskripsi; regsub -all "</i>" $deskripsi "" deskripsi; regsub -all "<br>" $deskripsi "" deskripsi;
 if {$tempatTurun == "Mekah"} {set tempatTurun "Makkiyyah"} else {set tempatTurun "Madaniyyah"};
 putquick "privmsg $c :\037\00353Nama Surah:\003\037 ($nomor) $namaLatin \0034-\003 $arti \0034-\003 $jumlahAyat ayat \0034-\003 $tempatTurun"
 putquick "privmsg $c :\037\00353Audio:\003\037 \037$audio\037"
 putquick "privmsg $c :\037\00353Deskripsi Surah:\003\037"
 set desc [newline $deskripsi]; foreach line $desc {if {$line != ""} {putquick "privmsg $c :$line"}}
}
proc all:surah {n c t} {
 catch {exec curl -A $::useragent -H "X-API-Key: $::apikey" -s --connect-timeout 5 --max-time 30 "https://ningkelle.id/tools/api.php?action=quran&mode=list" 2>/dev/null} data
 if {[catch {json::json2dict $data} json] || [dict get $json status] ne "success"} {return}
 set result ""
 foreach line [dict get $json data surah] {append result "(\00353[dict get $line nomor]\003)[dict get $line namaLatin] "}
 set result [newline $result]; foreach output $result {if {$output != ""} {putquick "notice $n :$output"}}
}
proc cari:ayat {n c t} {
 set t [formattedTXT $t]; set cari [lrange $t 1 end]; if {$cari == ""} {putquick "privmsg $c :Usage: .quran cari <keyword>"; return}
 set q [string map {" " "+"} $cari]
 catch {exec curl -A $::useragent -H "X-API-Key: $::apikey" -s --connect-timeout 5 --max-time 30 "https://ningkelle.id/tools/api.php?action=quran&mode=search&q=$q" 2>/dev/null} data
 if {[catch {json::json2dict $data} json] || [dict get $json status] ne "success"} {putquick "privmsg $c :\0034ERROR:\003 pencarian gagal"; return}
 set total [dict get $json data total_results]
 if {$total == 0} {putquick "privmsg $c :\037Quran:\037 \00359$cari\003 \00304»\003 hasil tidak ditemukan"; return}
 putquick "privmsg $c :\037Quran:\037 \00359$cari\003 \00304»\003 \002[commify $total]\002 hasil ditemukan"
 set result ""; foreach ayats [dict get $json data verse_keys] {append result "($ayats) "}
 putquick "privmsg $c :$result"
}
proc ayat:random {n c t} {
 catch {exec curl -A $::useragent -H "X-API-Key: $::apikey" -s --connect-timeout 5 --max-time 30 "https://ningkelle.id/tools/api.php?action=quran&mode=random" 2>/dev/null} data
 if {[catch {json::json2dict $data} json] || [dict get $json status] ne "success"} {putquick "privmsg $c :\0034ERROR:\003 ayat random gagal"; return}
 set d [dict get $json data]
 set number [dict get $d id]; set ayat [dict get $d verse_key]; set juz [dict get $d juz]; set page [dict get $d page]
 set result [newline [dict get $d translation]]; regsub -all "\"" $result "'" result
 putquick "privmsg $c :\00353\037Quran Random:\037\003 \(\002Qs. $ayat\002\) \0034-\003 Ayat ke \002[commify $number]\002 dari \002\00353[commify 6236]\003\002 ayat Quran \0034-\003 Juz ke \002$juz\002 \0034-\003 Hal. \002$page\002"
 foreach output $result {if {$output != ""} {putquick "privmsg $c :$output"}}
}
