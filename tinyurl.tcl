##### TinyURL
## .tiny <url>
## apitoken dari https://tinyurl.com/app/register, ganti di bawah.
## .chanset <#channel> +tiny
## butuh serbaserbiserbu.tcl (antiflood, formattedTXT)
set apitoken "1234567890ABCDEFGHIJKLMNOPQRSTUVWQYZ"
setudef flag tiny
bind pub - .tiny pub:tiny
proc pub:tiny {n u h c t} {
 if {![channel get $c tiny]} {return}; if {[antiflood]} {putquick "notice $n :pelan pelan pak sopir!"; return}
 set t [lindex [formattedTXT $t] 0]; if {$t == ""} {putquick "privmsg $c :Usage: .tiny <url>"; return}
 if {![string match -nocase "*.*" $t]} {putquick "privmsg $c :\0034ERROR:\003 Invalid URL"; return}
 set apiurl "https://api.tinyurl.com/create?api_token=$::apitoken"
 set body "\{\"url\": \"$t\",\"domain\": \"tinyurl.com\",\"description\": \"shortly\"\}"
 catch {exec curl --connect-timeout 5 -X POST $apiurl -H "accept: application/json" -H "Content-Type: application/json" -d $body 2>/dev/null} data
 if {[catch {set response [json::json2dict $data]}]} {putquick "privmsg $c :\0034ERROR:\003 gagal baca API tinyurl"; return}
 if {[dict exists $response code] && [dict get $response code] == 1} {putquick "privmsg $c :\0034ERROR:\003 [lindex [dict get $response errors] 0]"; return}
 putquick "privmsg $c :[dict get $response data tiny_url]"
}
putlog "+++ Tiny Short URL TCL Loaded..."
