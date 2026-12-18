# untuk menggunakan semua tcl disini, simpan file ini di dir scripts/
# lalu tambahkan di config : source scripts/serbaserbiserbu.tcl
# install package berikut:
# apt install tcl tcl-dev tcl8.6 tcl8.6-dev tcl-tls libsqlite3-tcl tcllib sqlite3 tcllib-critcl -y
# apt install libssl-dev libzzip-dev libreadline-dev libncurses-dev libperl-dev libicu-dev -y
####################################
package require Tcl
package require http
package require tls
package require json
package require textutil
# package require tdom
# package require eggdrop
http::register https 443 [list ::tls::socket -tls1 1 -ssl2 0 -ssl3 0 -autoservername 1]
# User-Agent global: semua curl pakai -A $::useragent, semua http::geturl
# pakai http::config di bawah. Kalau mau ganti UA, ubah SATU baris ini aja.
set useragent "IRCCloud/4.37 (iPhone; en-ID; iOS 18.6.2)"
http::config -proxyhost "" -useragent $useragent
proc formattedTXT {text} {regsub -all {\003([0-9]{1,2}(,[0-9]{1,2})?)?} $text "" text; regsub -all {[\002\037\026\035\017]} $text "" text; return $text}
proc commify {n {s ,} {g 3}} {regsub -all \\d(?=(\\d{$g})+([regexp -inline {\.\d*$} $n]$)) $n \\0$s}
proc noquote {t} {regsub -all {\."} $t {} t ; regsub -all {"}   $t {} t ; return $t}
proc nokurung {t} {regsub -all {[{}]} $t {} t; return $t}
proc antiflood {} {
 global floodprotect
 set now [unixtime]
 if {![info exists floodprotect]} {set floodprotect 0}
 set diff [expr $now - $floodprotect];
 if {$diff < 5} {return 1}
 set floodprotect $now;
 return 0
}
proc capitalize {sentence} {subst -nobackslashes -novariables [regsub -all {\S+} $sentence {[string totitle &]}]}
proc newline {input} {
 set output {};
 foreach line [split $input \n] {
  if {[string trim $line] eq ""} {continue}
  set wrapped [textutil::adjust $line -length 350]
  foreach subline [split $wrapped \n] {lappend output $subline}
 }
 return $output
}
# fixemoji: perbaiki huruf astral (emoji, huruf tebal Unicode) yang di Tcl 8.6
# kesimpen jadi surrogate pair dan tampil rusak di IRC.
# [string totitle $str 1 0] itu no-op casing, tapi memicu workaround
# unicodesup eggdrop 1.9.5+ untuk desurrogate jadi UTF-8 4-byte bener.
# Dipakai: set title [fixemoji $title] sebelum putquick/puthelp.
proc fixemoji {str} {
 return [string totitle $str 1 0]
}
