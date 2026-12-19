##### Auto News
## .chanset <#channel> +autonews
## apitoken tinyurl dari https://tinyurl.com/app/register, ganti di bawah.
set apitoken "1234567890ABCDEFGHIJKLMNOPQRSTUVWQYZ"
setudef flag autonews
proc tinyurl {url} {
 set apiurl "https://api.tinyurl.com/create?api_token=$::apitoken"
 set body "\{\"url\": \"$url\",\"domain\": \"tinyurl.com\",\"description\": \"shortly\"\}"
 catch {exec curl --connect-timeout 5 -X POST $apiurl -H "accept: application/json" -H "Content-Type: application/json" -d $body 2>/dev/null} data
 if {[catch {set response [json::json2dict $data]}]} {return $url}
 if {[dict exists $response code] && [dict get $response code] == 1} {return [lindex [dict get $response errors] 0]}
 return [dict get $response data tiny_url]
}
## detiknews
bind cron - "* * * * *" detiknews
proc detiknews {1 2 3 4 5} {
 set lastpub [exec cat news.detik]
 catch {exec curl --connect-timeout 5 -X GET https://news.detik.com/rss 2>/dev/null} data;
 regexp {</image>(.*?)<description>} $data x list
 regexp {<guid>(.*?)<.*<pubDate>(.*?)<.*<!\[CDATA\[(.*?)\]\]} $list x link update title
 if {$update == $lastpub} {return} else {exec echo $update > news.detik}; set link [tinyurl $link]
 foreach c [channels] {if {[channel get $c autonews] == 1} {putquick "privmsg $c :\002\detik.com\002 ($update) \0034-\003 $title \0034-\003 $link"}}
}
putlog "+++ news.detik.com TCL Loaded..."
## totabuan
bind cron - "* * * * *" totabuan
proc totabuan {1 2 3 4 5} {
 set lastpub [exec cat news.totabuan]
 catch {exec curl --connect-timeout 5 -X GET http://totabuan.co/feed/ 2>/dev/null} data;
 regexp {<channel>.*<item>(.*?)<category>} $data x list;
 regexp {<title>(.*?)</.*<link>(.*?)</.*<pubDate>(.*?)</} $list x title link update
 if {$update == $lastpub} {return} else {exec echo $update > news.totabuan}; set link [tinyurl $link]
 foreach c [channels] {if {[channel get $c autonews] == 1} {putquick "privmsg $c :\002\00304totabuan.co\003\002 ($update) \0034-\003 $title \0034-\003 $link"}}
}
putlog "+++ totabuan.co TCL Loaded..."
## GSMArena
bind cron - "* * * * *" gsmarenanews
proc gsmarenanews {1 2 3 4 5} {
 set lastpub [exec cat news.gsmarena]
 catch {exec curl -X GET https://www.gsmarena.com/rss-news-reviews.php3 2>/dev/null} data;
 regexp {<item>.*?<title><!\[CDATA\[([^<]+)\]\]></title>} $data x title
 regexp {<item>.*?<link>([^<]+)</link>} $data x link
 regexp {<item>.*?<pubDate>([^<]+)</pubDate>} $data x pubdate
 if {$pubdate == $lastpub} {return} else {exec echo $pubdate > news.gsmarena}
 set link [tinyurl $link]
 set time [clock scan $pubdate -format {%a, %d %b %Y %H:%M:%S %z}];
 set update [clock format $time -format {%d-%m-%y %H:%M %Z} -timezone :Asia/Jakarta]
 foreach c [channels] {if {[channel get $c autonews] == 1} {putquick "privmsg $c :\002\00304GSM\003Arena.com\002 ($update) \0034-\003 $title \0034-\003 $link"}}
}
putlog "+++ GSMArena.com TCL Loaded..."
