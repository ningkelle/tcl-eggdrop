setudef flag chanlimit; # .chanset #channel +chanlimit
bind cron - "* * * * *" chanlimit
proc chanlimit {1 2 3 4 5} {
 foreach c [channels] {
  if {[channel get $c chanlimit] && [botisop $c]} {
   set newlimit [expr {[llength [chanlist $c]] + 5}]
   set modes [getchanmode $c]
   set currentlimit [expr {[string match "*l*" [lindex $modes 0]] ? [lindex $modes end] : 0}]
   if {abs($currentlimit - $newlimit) > 1} {putquick "mode $c +l $newlimit"}
  }
 }
}
putlog "+++ ChanLimit TCL Loaded..."
