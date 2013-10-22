@set self=%0
@if %php%*==* set php=php
@if exist php.ini set phpini=-cphp.ini
@if "%phpini%"=="" set phpini=-dextension_dir=./
@%php% %phpini% -r"$_SERVER['argv'][0]=str_replace(chr(34),'',getenv('self'));if($var=implode('',file($_SERVER['argv'][0].((file_exists($_SERVER['argv'][0]))?'':'.bat'))))eval(preg_replace('/([\S](?=.*<\?)|^<\?\w*|^\?>\s*$)/ms','',$var));if(substr(getenv('self'),1,-1)==$_SERVER['argv'][0])passthru('pause');" -- %1 %2 %3 %4 %5 %6 %7 %8 %9
@goto:eof
<?php $ver = "fb_tools 0.09 (c) 22.10.2013 by Michael Engelke <http://www.mengelke.de>";

$cfg = array(
	'host'	=> 'fritz.box',		// Fritz!Box-Addresse
	'pass'	=> 'password',		// Fritz!Box Kennwort
	'user'	=> false,		// Fritz!Box Username (Optional)
	'port'	=> 80,			// Fritz!Box HTTP-Port (Normalerweise immer 80)
	'fiwa'	=> 100,			// Fritz!Box Firmware (Nur Intern)
	'upnp'	=> 49000,		// Fritz!Box UPnP-Port (Normalerweise immer 49000)
	'sbuf'	=> 4096,		// TCP/IP Socket-Buffergröße
	'tout'	=> 3,			// TCP/IP Socket-Timeout
	'char'	=> 'auto',		// Zeichenkodierung der Console (auto/ansi/oem/utf8)
//	'help'	=> false,		// Hilfe ausgeben
//	'dbug'	=> false,		// Debuginfos ausgeben
	'error' => array(),		// Fehlerlogs
);

function out($str,$die = false) {
 $var = $GLOBALS['cfg']['char'];
 if($var == 'oem')
  $str = strtr($str,array('ä' => chr(132), 'ö' => chr(148), 'ü' => chr(129), 'Ä' => chr(142), 'Ö' => chr(153), 'Ü' => chr(154), 'ß' => chr(225), "\n" => "\r\n"));
 elseif($var == 'utf8')
  $str = utf8_encode($str);
 if($die) {
  if(@$GLOBALS['cfg']['dbug']) {
   if($GLOBALS['cfg']['dbug'] === 9)			// Globals bei -d:9 ausgeben
    $str .= out("Globals:\n".print_r($GLOBALS,true));
   elseif($GLOBALS['cfg']['error'])			// Fehler bei -d ausgeben
    $str .= out("Debug:\n".print_r($GLOBALS['cfg']['error'],true));
  }
  die($str);
 }
 else
  return $str;
}

function request($method,$page,$body=false,$head=array(),$port=false,$host=false) {
 global $cfg;
 foreach(array('host','port') as $var)		// Host & Port setzen
  if(!$$var)
   $$var = $cfg[$var];

 if($mode = preg_match('/^(\w+)(?:-(\w+))?/',$method,$var)) {
  $method = strtoupper($var[1]);
  $mode = (isset($var[2])) ? $var[2] : (($var[1] == strtolower($var[1])) ? true : false);	// Result-Modus festlegen
 }

 if(@$cfg['dbug'] > 2)
  echo out("$host:$port ");

 if($fp = @fsockopen($host,$port,$errnr,$errstr,$cfg['tout'])) {	// Verbindung aufbauen
#  if(is_array($body)) {					// Request-Daten vorbereiten
#   foreach($body as $key => $var)
#    $body[$key] = urlencode($key)."=".urlencode($var);
#   $body = implode('&',$body);
#  }
  if($method == 'POST') {				// POST-Request vorbereiten
   if(is_array($body)) {				// Multipart-Post vorbereiten
    $row = "---".md5(rand().time());
    foreach($body as $key => $var)
     $body[$key] = "$row\r\nContent-Disposition: form-data; name=\"$key\"\r\n\r\n$var\r\n";
    $body = implode('',$body)."$row--\r\n";
    $var = "multipart/form-data; boundary=$row";
   }
   else
    $var = 'application/x-www-form-urlencoded';		// Standard Post
   if(!isset($head['content-type']))
    $head['content-type'] = $var;
   if(!isset($head['content-length']))
    $head['content-length'] = strlen($body);
   $body = "\r\n$body";
  }
  elseif($method == 'GET' and $body) {			// GET-Request vorbereiten
   $page .= "?$body";
   $body = "\r\n";
  }
  else
   $body = "\r\n";
  if(!isset($head['host']))				// Host zum Header hinzufügen
   $head['host'] = $host;
  if(!isset($head['connection']))			// Connection zum Header hinzufügen
   $head['connection'] = "Closed";
  foreach($head as $key => $var)			// Header vorbeireiten
   $head[$key] = preg_replace('/(?<=^|\W)\w/e','strtoupper("$0")',strtolower($key)).": $var";
  $head = "HTTP/1.1\r\n".implode("\r\n",$head)."\r\n";
  if(@$cfg['dbug'] > 2)
   echo out("$method $page ".((@$cfg['dbug'] > 3) ? $head : "")."$body\n\n");
  fputs($fp,"$method $page $head$body");		// Request Absenden
  $rp = "";						// Antwort vorbereiten
  while(!feof($fp))
   $rp .= fread($fp,$cfg['sbuf']);
  fclose($fp);
  if($mode and preg_match('/^(http[^\r\n]+)(.*?)\r\n\r\n(.*)$/is',$rp,$array)) {	// Header vom Body trennen
   $fp = array($array[1]);
   if(count($array) > 0 and preg_match_all('/^([^\s:]+):\s*(.*)\s*$/m',$array[2],$array[0]))
    foreach($array[0][2] as $key => $var)
     $fp[preg_replace('/(?<=^|\W)\w/e','strtoupper("$0")',$array[0][1][$key])] = $var;
   $fp[1] = $array[3];
  }
  else
   $fp = $rp;
 }
 else
  $GLOBALS['cfg']['error'][] = array("$host:$port",$errno,$errstr);
 if(@$cfg['dbug'] > 4)
  echo out(print_r($rp,true)."\n");
 return $fp;
}

function getsockerror() {
 return ($var = end($GLOBALS['cfg']['error'])) ? "Fehler: $var[0] nicht gefunden!\n\n$var[2]\n" : false;
}

function response($xml,$pass) {				// Response berechnen
 return (preg_match('!<Challenge>(\w+)</Challenge>!',$xml,$var)) ? "response=$var[1]-".md5(preg_replace('!.!',"\$0\x00","$var[1]-$pass")) : false;
}

function login($pass=false,$user=false) {		// In der Fritz!Box einloggen
 global $cfg;
 foreach(array('user','pass') as $var)			// User & Pass setzen
  if(!$$var)
   $$var = $GLOBALS['cfg'][$var];
 $sid = false;
 $page = "/login_sid.lua";
 if($rp = request('GET',$page)) {			// Login lua ab 05.29
  if(($auth = response($rp,$pass)) and preg_match('/<SID>(?!0{16})(\w+)<\/SID>/',$rp = request('POST',$page,(($user) ? "$auth&username=$user" : $auth)),$var)) {
   $sid = $var[1];
   $cfg['fiwa'] = 529;
  }
  else {						// Login cgi ab 04.74
   $page = "/cgi-bin/webcm";
   $data = "getpage=../html/login_sid.xml";
   if(!$rp or !$auth = response(($rp),$pass))
    $auth = response(request('GET',"$page?$data"),$pass);
    if($auth and preg_match('/<SID>(\w+)<\/SID>/',request('POST',$page,"$data&login:command/$auth"),$var)) {
    $sid = (preg_match('/0{16}/',$var[1])) ? false : $var[1];
    $cfg['fiwa'] = 474;
   }
   else {						// Login classic
    if(!preg_match('/Anmeldung/',request('POST',$page,"login:command/password=$pass")))
     $sid = true;
   }
  }
 }
 return $cfg['sid'] = $sid;				// SID zurückgeben
}

function logout($sid) {
 $page = ($GLOBALS['cfg']['fiwa'] < 529) ? "/cgi-bin/webcm" : "/login_sid.lua";
 if(is_string($sid))					// Ausloggen
  request('get',$page,"security:command/logout=1&logout=1&sid=$sid");
}

function supportcode($str = false) {
 if(!$str and !$str = request('GET','/cgi-bin/system_status'))
  return getsockerror();
 return (preg_match('!
	([^<>-]+)-
	(\w+)-
	([01]\d|2[0-3])([0-2]\d|3[01])(0\d|1[01])-
	([0-2]\d|3[01])([0-5]\d|6[0-3])([0-2]\d|3[01])-
	([0-7]{6})-
	([0-7]{6})-
	(1[49]|21|78|8[35])(67|79)(\d\d)-(\d{2,3})(\d\d)(\d\d)-
	(\d+)-
	(\w+)(?:-(\w+))?
	!x',$str,$array))
  ?	"\nModell: $array[1]\n"
	."Firmware: $array[14].$array[15].$array[16]\n"
	."Version: $array[17]\n"
	.((@$array[19]) ? "Sprache: ".strtr($array[19],array('de' => 'Deutsch', 'en' => 'Englisch'))."\n" : '')
	."Branding: $array[18]\n"
	."Annex: $array[2]\n\n"
	."Laufzeit:".preg_replace(array('/(?<= )0+ \w+(, )?|(?<= )0+(?=\d)/','/, $/','/( 1 \w+)\w(?=,|\s)/'),array('','','$1')," $array[6] Jahre, $array[5] Monate, $array[4] Tage, $array[3] Stunden\n")
	."Neustarts: " .($array[7] * 32 + $array[8])."\n\n"
	."debug.cfg: ".(($array[11]%64 == 14) ? "nicht gefunden" : "hat " . (($array[11]%64 == 19) ? "weniger" : "mehr") . " als 10 Zeichen")."\n"
	."fw_attrib: " . (($array[11] < 64) ? "Nicht " : "") . "gesetzt\n\n"
	."OEM: ".(($array[12] == 67) ? "Custom" : "Original")."\n"
	."RunClock: $array[13]\n"
  :	"Unbekannt: $str";
}

function upnprequest($page,$ns,$rq,$exp=false) {
 $rp = request('POST',$page,utf8_encode("<"."?xml version=\"1.0\" encoding=\"utf-8\"?>\n"
	."<s:Envelope xmlns:s=\"http://schemas.xmlsoap.org/soap/envelope/\" s:encodingStyle=\"http://schemas.xmlsoap.org/soap/encoding/\">\n"
	."<s:Body><u:$rq xmlns:u=$ns /></s:Body>\n"
	."</s:Envelope>"),array('content-type' => 'text/xml; charset="utf-8"','soapaction' =>  "\"$ns#$rq\""),$GLOBALS['cfg']['upnp']);
 return ($exp) ? ((preg_match("/<$exp>(.*?)<\/$exp>/",$rp,$var)) ? $var[1] : false) : $rp;
}

function getexternalip() {
 foreach(array('CommonIFC1','IPConn1') as $key)
  if($var = upnprequest('/upnp/control/WAN'.$key,'urn:schemas-upnp-org:service:WANIPConnection:1','GetExternalIPAddress','NewExternalIPAddress'))
   break;
 return $var;
}

function forcetermination() {
 return upnprequest('/upnp/control/WANIPConn1','urn:schemas-upnp-org:service:WANIPConnection:1','ForceTermination');
}

function supportdaten($file,$sid=false) {
 if(!$sid)
  $sid = $GLOBALS['cfg']['sid'];
 $array = array();
 if($sid and $sid !== true)
  $array['sid'] = $sid;
 $array['SupportData'] = '';
 if($data = request('post','/cgi-bin/firmwarecfg',$array)) {
  $file = preg_replace('/[<>\[\]:\/\\\\"*?|]/','_',($file) ? $file : ((@preg_match('/filename="(.*)"/',$data['Content-Disposition'],$var)) ? $var[1] : "supportdaten.txt"));
  if($fp = fopen($file,'w')) {
   fputs($fp,$data[1]);
   fclose($fp);
   return true;
  }
  else
   return "$file kann nicht geschrieben werden!";
 }
 else
  return "Keine Daten erhalten!";
}

function dial($dial,$port=false,$sid=false) {		// Wahlhilfe
 if(!$sid)
  $sid = $GLOBALS['cfg']['sid'];
 $dial = urlencode(preg_replace('/[^\d*#]/','',$dial));
 $port = ($port) ? preg_replace('/\D+/','',$port) : false;
 if($GLOBALS['cfg']['fiwa'] == 529) {
  if($port)
   request('POST',"/fon_num/dial_foonbook.lua","clicktodial=on&port=$port&btn_apply=&sid=$sid");
  request('GET',"/fon_num/fonbook_list.lua",(($dial == '') ? "hangup=&orig_port=$port" : "dial=$dial")."&sid=$sid");
 }
 else
  request('POST',"/cgi-bin/webcm","telcfg:settings/UseClickToDial=1"
	.(($dial == '') ? "&telcfg:command/Hangup=" : "&telcfg:command/Dial=$dial")
	.(($port) ? "&telcfg:settings/DialPort=$port" : "")."&sid=$sid");
}

if(isset($_SERVER['argv']) and count($_SERVER['argv']) > 0) {	// CLI-Modus
 $script = realpath ($_SERVER['argv'][0]);
 $self = basename($script);
 $pmax = count($_SERVER['argv']);
 $pset = 1;	// Optionszähler
 if(@preg_match('/^(?:([^:]+):)?(?:([^@]+)@)?(?=\S*[.:])([\w.-]+\.[\w-]+|\[[a-f\d:]+\])(?::(\d{1,5}))?$/i',$_SERVER['argv'][$pset],$array)) {	// Fritz!Box Anmeldedaten holen
  $cfg['host'] = $array[3];
  if(@$array[1])
   $cfg['user'] = $array[1];
  if(@$array[2])
   $cfg['pass'] = $array[2];
  if(@$array[4])
   $cfg['port'] = $array[4];
  $pset++;
 }

# Char ermitteln
 if($cfg['char'] == 'auto') {
  if(isset($_SERVER['LANG']) and preg_match('/((?:iso-)?8859-1)|(UTF-?8)/i',$_SERVER['LANG'],$var))
   $cfg['char'] = ($var[1]) ? 'ansi' : 'utf8';
  elseif(isset($_SERVER['SystemDrive']) and isset($_SERVER['SystemRoot']) and isset($_SERVER['APPDATA']))
   $cfg['char'] = 'oem';
  elseif(isset($_SERVER['HOME']) and isset($_SERVER['USER']) and isset($_SERVER['TERM']) and isset($_SERVER['SHELL']))
   $cfg['char'] = 'utf8';
  else
   $cfg['char'] = 'ansi';
 }

# Optionen setzen
 if($_SERVER['argv'][$pmax-1]{0} == '-' and preg_match_all('/-(\w)(?::(\w+))?/',$_SERVER['argv'][$pmax-1],$array)) {
  $pmax--;
  foreach($array[1] as $key => $var) {
   if($var == 'h')
    $cfg['help'] = ($val = intval($array[2][$key]) and $val == $array[2][$key]) ? $val : true;
   if($var == 'd')
    $cfg['dbug'] = ($val = intval($array[2][$key]) and $val == $array[2][$key]) ? $val : true;
   if($var == 'c')
    $cfg['char'] = $array[2][$key];
   if($var == 't' and $array[2][$key] == $val = intval($array[2][$key]))
    $cfg['tout'] = $val;
   if($var == 'b' and $array[2][$key] == $val = intval($array[2][$key]))
    $cfg['sbuf'] = $val;
  }
 }

# Parameter auswerten
 if($pset < $pmax and preg_match('/^
	((?<i>(Info|i))
	|(?<ss>(System)?Status|ss)
	|(?<gip>GetIP|gip)
	|(?<rc>ReConnect|rc)
	)$/ix',$_SERVER['argv'][$pset],$val)) {		// Modes ohne Login
  $pset++;
  if(@$val['i']) {					// Info
   if(@$cfg['help'])
    out("$self [Info|i]\n\n"
	."Beispiel:\n"
	."$self info\n"
	."$self i -d\n",1);
   if(@$cfg['dbug']) {
    phpinfo();
    exit;
   }
   else
    out("$ver\n".php_uname()."\nPHP ".phpversion()."/".php_sapi_name()."\n\nFile: $script\nMD5:  ".md5_file($script)."\nSHA1: ".sha1_file($script)."\n",1);
  }
  elseif(@$val['ss']) {					// SystemStatus
   if(@$cfg['help'])
    out("$self fritz.box:port [systemstatus|status|ss] <supportcode>\n\n"
	."Beispiele:\n"
	."$self systemstatus\n"
	."$self 169.254.1.1 status\n"
	."$self ss \"FRITZ!Box Fon WLAN 7390-B-010203-040506-000000-000000-147902-840522-22574-avm-de\"\n",1);
   out(supportcode(($pset < $pmax) ? $_SERVER['argv'][$pset] : false),1);
  }
  elseif(@$val['gip']) {				// Get Extern IP
   if(@$cfg['help'])
    out("$self fritz.box:port [getip|gip]\n\n"
	."Beispiele:\n"
	."$self getip\n"
	."$self 169.254.1.1 gip\n",1);
   if($var = getexternalip())
    out("IPv4: $var\n",1);
   elseif($var = getsockerror())
    out($var,1);
   else
    out("Keine Externe IP-Adresse verfügbar\n",1);
  }
  elseif(@$val['rc']) {					// ReConnect
   if(@$cfg['help'])
    out("$self fritz.box:port [reconnect|rc]\n\n"
	."Beispiele:\n"
	."$self reconnect\n"
	."$self 169.254.1.1 rc\n",1);
   out(($var = forcetermination()) ? "Ok\n" : getsockerror(),1);
  } 
 }
 elseif($pset < $pmax and preg_match('/^
	((?<sd>SupportDaten|sd)
	|(?<d>Dial|d)
	)$/ix',$_SERVER['argv'][$pset],$val)) {		// Modes mit Login
  $pset++;

  if(@$cfg['help'] or $sid = $cfg['sid'] = login()) {

   if(@$val['sd']) {					// Supportdaten
    if(@$cfg['help'])
     out("$self user:pass@fritz.box:port [SupportDaten|sd] <filename>\n\n"
	."Beispiele:\n"
	."$self password@fritz.box supportdaten support.txt\n"
	."$self 169.254.1.1 sd\n",1);
    $text = supportdaten(($pset < $pmax) ? $_SERVER['argv'][$pset] : false);
    if($text !== true)
     echo out($text);
   }

   elseif(@$val['d']) {					// Dial
    if(@$cfg['help'] or $pset == $pmax)
     out("$self user:pass@fritz.box:port [Dial|d] [Rufnummer] <Telefon>\n\n"
	."Beispiele:\n"
	."$self password@fritz.box dial 0123456789 50\n"
	."$self username:password@fritz.box dial \"#96*7*\"\n"
	."$self 169.254.1.1 d -\n",1);
    echo out(dial($_SERVER['argv'][$pset++],(($pset < $pmax) ? $_SERVER['argv'][$pset++] : false)));
   }

   logout($sid);
  }
  else
   out("Login fehlgeschlagen!\n",1);

 }

 else
  out("$self user:pass@fritz.box:port [mode] <mode-parameter> ... <option>\n".((@$cfg['help']) ? <<<eof
\nModes:
GetIP        - Aktuelle externe IPv4-Adresse ausgeben(1)
Dial         - Rufnummer wählen(2)
Info         - FB-Tools Version, PHP Version, MD5/SHA1 Checksum 
ReConnect    - Neueinwahl ins Internet(1)
SupportDaten - AVM-Supportdaten Speichern(2)
SystemStatus - Version, Laufzeiten, Neustarts und Systemstatus ausgeben(2)

(1) Aktiviertes UPnP erforderlich / (2) Anmeldung mit Logindaten erforderlich
[ ] Pflicht / < > Optional

Optionen:
-b:<Bytes>         - Buffergröße ($cfg[sbuf])
-c:<ansi|oem|utf8> - Kodierung der Umlaute ($cfg[char])
-d                 - Debuginfos
-h                 - Hilfe
-t:<Sekunden>      - TCP/IP Timeout ($cfg[tout])\n
eof
: "\nWeitere Hilfe bekommen Sie mit der -h Option\n"),1);
}

/*
toDo:
- traffic (get & set)

*/?>
