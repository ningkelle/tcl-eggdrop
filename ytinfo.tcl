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
  regsub -all {P} $duration "" duration
  if {[regexp {^[0-9]*DT[0-9]*H} $duration]} {
   regexp {(^[0-9]*DT)?([0-9]*H)} $duration x days hours
   regsub -all {DT} $days "" days
   regsub -all {H} $hours "" hours
   set hours [expr ($days * 24) + $hours]
   set nh "${hours}H"
   regsub -all {^.*H} $duration "$nh" duration
  } elseif {[regexp {^[0-9]*D} $duration]} {
   regexp {^[0-9]*D} $duration days
   regsub -all {D} $days "" days
   set hours [expr $days * 24]
   set nh "${hours}H"
   regsub -all {^.*D} $duration "$nh" duration
  }
  regsub -all {T} $duration "" duration
  if {[regexp {^[0-9].*H$} $duration]} {
   set duration "${duration}00M00S"
  } elseif {[regexp {^[0-9]*H[0-9]*S$} $duration]} {
   regsub {H} $duration "H00M" duration
  } elseif {[regexp {^[0-9]*M$} $duration]} {
   regsub {M} $duration "M00S" duration
  }
  regsub -all {H|M} $duration ":" duration
  regsub -all {S} $duration "" duration
  if { [string index $duration 0] == "0" || $duration == "P0D" } {
   set duration "live"
  } elseif { [string index $duration end-1] == ":" } {
   set sec [string index $duration end]
   set trim [string range $duration 0 end-1]
   set duration ${trim}0$sec
  } elseif { [string index $duration end-2] != ":" } {
   set duration "${duration}s"
  }
  set pubtime [clock scan $publishedAt -format {%Y-%m-%dT%H:%M:%S%z}]
  set publishedAt [clock format $pubtime -format {%d-%b-%Y %H:%M %Z} -timezone :Asia/Jakarta]
 }
 if {[info exists title]} {putquick [fixemoji "privmsg $c :\037Title:\037 $title \0034-\003 \037Uploader:\037 $channelTitle \0034-\003 \037Published:\037 $publishedAt \0034-\003 \037Duration:\037 $duration \0034-\003 \037Views:\037 $viewCount \0034-\003 \037Likes:\037 $likeCount \0034-\003 \037Comments:\037 $commentCount"]}
}
