# ytinfo.tcl - tempel link youtube di channel, info videonya keluar sendiri
# butuh serbaserbiserbu.tcl (antiflood, formattedTXT, commify, fixemoji)
# aktifin per channel: .chanset #channel +youtubeinfo
# apikey youtube bikin sendiri di console.cloud.google.com
set apikey "AIzaSy_xxxxxxxx"
setudef flag youtubeinfo

bind pubm - * pub:ytinfo
proc pub:ytinfo {n u h c t} {
 set t [lindex [split [formattedTXT $t]] 0]
 set regex {(?:http(?:s|).{3}|)(?:www.|)(?:youtube.com\/watch\?.*v=|youtu\.be\/|youtube.com\/shorts\/|youtube.com\/live\/)([\w-]{11})}
 if {[regexp -nocase -- $regex $t url id]} {
  if {![channel get $c youtubeinfo]} {return} ; if {[antiflood $h]} {putquick "notice $n :pelan pelan pak sopir!" ; return}
  set apikey $::apikey
  if {[catch {set yturl [http::geturl https://www.googleapis.com/youtube/v3/videos?id=$id&key=$apikey&part=snippet,statistics,contentDetails&fields=items(snippet(title,channelTitle,publishedAt),statistics(viewCount,likeCount,commentCount),contentDetails(duration)) -timeout 3000]} error ]} {putquick "privmsg $c :\0034ERROR:\003 $error"; return}
  set ytdata [http::data $yturl] ; set response [json::json2dict $ytdata] ; http::cleanup $yturl
  set items [lindex [dict get $response items] 0] ; if {![dict exists $items snippet]} {putquick "privmsg $c :\0034ERROR:\003 Invalid YouTube ID" ; return}
  foreach item {snippet contentDetails statistics} {set $item [dict get $items $item]}
  foreach snip {publishedAt title channelTitle} {set $snip [dict get $snippet $snip]}
  if {[dict exists $statistics viewCount]} {set viewCount [commify [dict get $statistics viewCount]]} else {set viewCount "0"}
  if {[dict exists $statistics likeCount]} {set likeCount [commify [dict get $statistics likeCount]]} else {set likeCount "0"}
  if {[dict exists $statistics commentCount]} {set commentCount [commify [dict get $statistics commentCount]]} else {set commentCount "0"}
  set duration [dict get $contentDetails duration]
  regexp {P(?:(\d+)D)?T?(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?} $duration -> d h m s
  foreach v {d h m s} {if {[set $v] eq ""} {set $v 0}}
  set total [expr {$d*86400 + $h*3600 + $m*60 + $s}]
  if {$total == 0} {set duration "live"} elseif {$total >= 3600} {
   set duration [format "%d:%02d:%02d" [expr {$total/3600}] [expr {($total%3600)/60}] [expr {$total%60}]]
  } else {
   set duration [format "%d:%02d" [expr {$total/60}] [expr {$total%60}]]
  }
  set pubtime [clock scan $publishedAt -format {%Y-%m-%dT%H:%M:%S%z}]
  set publishedAt [clock format $pubtime -format {%d-%b-%Y %H:%M %Z} -timezone :Asia/Jakarta]
 }
 if {[info exists title]} {putquick [fixemoji "privmsg $c :\037Title:\037 $title \0034-\003 \037Uploader:\037 $channelTitle \0034-\003 \037Published:\037 $publishedAt \0034-\003 \037Duration:\037 $duration \0034-\003 \037Views:\037 $viewCount \0034-\003 \037Likes:\037 $likeCount \0034-\003 \037Comments:\037 $commentCount"]}
}
putlog "+++ YouTube Info TCL Loaded..."
