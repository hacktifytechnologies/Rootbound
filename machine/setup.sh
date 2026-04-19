#!/bin/bash
# =============================================================================
# SecureCorp CTF — Web Setup (LFI Challenge) - FINAL WORKING VERSION
# Login: admin / admin@123
# LFI: app.php?page=../../../etc/.secrets/credentials.txt
# =============================================================================

set -e

echo "[*] Installing Apache + PHP..."
# [PRE-INSTALLED] package index update
# apt update -qq
# [PRE-INSTALLED] apache2 php libapache2-mod-php
# apt install -y apache2 php libapache2-mod-php
# [PRE-INSTALLED] rewrite module already enabled
# a2enmod rewrite

# Fix PHP config for LFI testing
# [PRE-INSTALLED] php.ini patched in snapshot
# sed -i 's/allow_url_include = Off/allow_url_include = On/' /etc/php/*/apache2/php.ini 2>/dev/null || true
# [PRE-INSTALLED] php.ini patched in snapshot
# sed -i 's/open_basedir =.*/open_basedir = ;/' /etc/php/*/apache2/php.ini 2>/dev/null || true

service apache2 start

echo "[*] Building web structure..."
mkdir -p /var/www/html/{pages,/etc/.iaf}

# ─────────────────────────────────────────
# index.php — Login portal (unchanged)
# ─────────────────────────────────────────
cat << 'PHPEOF' > /var/www/html/index.php
<?php
session_start();
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $username = $_POST['username'] ?? '';
    $password = $_POST['password'] ?? '';
    if ($username === 'admin' && $password === 'admin@123') {
        $_SESSION['authenticated'] = true;
        $_SESSION['user'] = 'admin';
        header('Location: app.php?page=home');
        exit;
    } else {
        $error = "INVALID CREDENTIALS";
    }
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width,initial-scale=1"/>
  <title>SecureCorp — Secure Access Gateway</title>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Mono:wght@300;400;600&family=Barlow+Condensed:wght@400;600;700&display=swap" rel="stylesheet">
  <style>
    *,*::before,*::after{box-sizing:border-box;margin:0;padding:0}
    :root{--bg:#03080f;--card:#091525;--border:#0e2035;--border2:#163052;
      --cyan:#00e5ff;--blue:#1565c0;--green:#00e676;--red:#ff1744;
      --text:#b0cce0;--muted:#3d5a70;--white:#e8f4ff;}
    html,body{height:100%;background:var(--bg);color:var(--text);
      font-family:'IBM Plex Mono',monospace;overflow:hidden;}
    body::after{content:'';position:fixed;inset:0;z-index:998;pointer-events:none;
      background:repeating-linear-gradient(0deg,transparent,transparent 3px,
      rgba(0,0,0,0.08) 3px,rgba(0,0,0,0.08) 4px);}
    #cvs{position:fixed;inset:0;z-index:0;opacity:.4;}
    .bar{position:fixed;top:0;left:0;right:0;height:44px;z-index:100;
      background:rgba(3,8,15,.92);border-bottom:1px solid var(--border);
      backdrop-filter:blur(12px);display:flex;align-items:center;
      justify-content:space-between;padding:0 28px;}
    .bar-id{font-size:11px;letter-spacing:4px;color:var(--cyan);text-transform:uppercase;}
    .bar-r{font-size:10px;color:var(--muted);letter-spacing:2px;display:flex;align-items:center;gap:16px;}
    .dot{width:6px;height:6px;border-radius:50%;background:var(--green);
      display:inline-block;margin-right:6px;animation:blink 1.8s infinite;}
    @keyframes blink{0%,100%{opacity:1}50%{opacity:.2}}
    .brk{position:fixed;width:50px;height:50px;border-color:var(--blue);border-style:solid;opacity:.4;z-index:2;}
    .tl{top:54px;left:16px;border-width:2px 0 0 2px}
    .tr{top:54px;right:16px;border-width:2px 2px 0 0}
    .bl{bottom:40px;left:16px;border-width:0 0 2px 2px}
    .br{bottom:40px;right:16px;border-width:0 2px 2px 0}
    .wrap{position:relative;z-index:10;display:flex;flex-direction:column;
      align-items:center;justify-content:center;height:100vh;padding-top:44px;}
    .logo{text-align:center;margin-bottom:40px;animation:rise .6s ease both;}
    @keyframes rise{from{opacity:0;transform:translateY(-18px)}to{opacity:1;transform:none}}
    .hex-wrap{width:76px;height:76px;margin:0 auto 16px;}
    .hex-wrap svg{width:100%;height:100%;}
    .spin{animation:spin 10s linear infinite;transform-origin:center;}
    .cspin{animation:spin 7s linear infinite reverse;transform-origin:center;}
    @keyframes spin{to{transform:rotate(360deg)}}
    .brand{font-family:'Barlow Condensed',sans-serif;font-size:36px;font-weight:700;
      letter-spacing:8px;color:var(--white);text-transform:uppercase;}
    .brand em{color:var(--cyan);font-style:normal;}
    .tagline{font-size:9px;letter-spacing:4px;color:var(--muted);margin-top:5px;text-transform:uppercase;}
    .card{background:var(--card);border:1px solid var(--border2);border-radius:3px;
      width:400px;padding:32px 38px;position:relative;animation:rise .7s ease .15s both;
      box-shadow:0 8px 40px rgba(0,0,0,.5);}
    .card::before{content:'';position:absolute;top:-1px;left:25%;right:25%;height:2px;
      background:linear-gradient(90deg,transparent,var(--cyan),transparent);}
    .c-head{font-size:9px;letter-spacing:4px;color:var(--muted);text-transform:uppercase;
      text-align:center;margin-bottom:20px;}
    .alert-box{display:flex;align-items:center;gap:10px;
      background:rgba(255,23,68,.04);border:1px solid rgba(255,23,68,.12);
      border-radius:2px;padding:9px 12px;margin-bottom:20px;}
    .alert-box span:first-child{color:var(--red);font-size:11px;}
    .alert-box span:last-child{font-size:9px;letter-spacing:1.5px;
      color:rgba(255,80,100,.65);text-transform:uppercase;}
    .fgroup{margin-bottom:14px;}
    .flabel{display:block;font-size:9px;letter-spacing:3px;color:var(--muted);
      text-transform:uppercase;margin-bottom:7px;}
    .finput{width:100%;background:rgba(0,0,0,.5);border:1px solid var(--border);
      border-radius:2px;padding:10px 14px;color:var(--text);
      font-family:'IBM Plex Mono',monospace;font-size:12px;outline:none;
      transition:border-color .2s,box-shadow .2s;}
    .finput:focus{border-color:var(--blue);box-shadow:0 0 0 3px rgba(21,101,192,.14);}
    .finput::placeholder{color:var(--muted);opacity:.5;}
    .errmsg{display:<?php echo isset($error) ? 'block' : 'none'; ?>;margin-top:10px;padding:8px 12px;
      background:rgba(255,23,68,.06);border:1px solid rgba(255,23,68,.2);
      border-radius:2px;font-size:10px;letter-spacing:1.5px;color:rgba(255,80,100,.8);}
    .btn{width:100%;margin-top:20px;padding:13px;
      background:linear-gradient(135deg,#1565c0,#0d47a1);
      border:1px solid #1976d2;border-radius:2px;color:#fff;
      font-family:'Barlow Condensed',sans-serif;font-size:15px;font-weight:700;
      letter-spacing:4px;text-transform:uppercase;cursor:pointer;transition:all .2s;}
    .btn:hover{box-shadow:0 0 22px rgba(0,229,255,.2);transform:translateY(-1px);}
    .btn:active{transform:none;}
    .foot{margin-top:16px;text-align:center;font-size:9px;letter-spacing:1.5px;color:var(--muted);}
    .foot a{color:var(--blue);text-decoration:none;}
    .ticker{position:fixed;bottom:0;left:0;right:0;height:30px;z-index:100;
      background:rgba(3,8,15,.95);border-top:1px solid var(--border);overflow:hidden;}
    .tick-in{display:flex;align-items:center;height:100%;white-space:nowrap;
      animation:tick 35s linear infinite;font-size:10px;color:var(--muted);letter-spacing:1.5px;}
    @keyframes tick{from{transform:translateX(100vw)}to{transform:translateX(-100%)}}
    .tick-in b{color:var(--cyan);margin-right:8px;}.ti{margin-right:90px;}
  </style>
</head>
<body>
<canvas id="cvs"></canvas>
<div class="brk tl"></div><div class="brk tr"></div>
<div class="brk bl"></div><div class="brk br"></div>
<div class="bar">
  <div class="bar-id">&#9672; SECURECORP / SECURE ACCESS GATEWAY</div>
  <div class="bar-r">
    <span><span class="dot"></span>TLS 1.3 ACTIVE</span>
    <span>NODE: SC-EDGE-07</span>
    <span id="btime">--:--:-- UTC</span>
  </div>
</div>
<div class="wrap">
  <div class="logo">
    <div class="hex-wrap">
      <svg viewBox="0 0 80 80" fill="none" xmlns="http://www.w3.org/2000/svg">
        <polygon points="40,5 70,22.5 70,57.5 40,75 10,57.5 10,22.5" stroke="#0e2035" stroke-width="1.5" fill="none"/>
        <g class="spin"><polygon points="40,12 63,25 63,55 40,68 17,55 17,25" stroke="#1565c0" stroke-width="1" fill="none" stroke-dasharray="5 8"/></g>
        <g class="cspin"><circle cx="40" cy="40" r="16" stroke="#00e5ff" stroke-width=".6" fill="none" stroke-dasharray="3 5"/></g>
        <polygon points="40,20 56,29 56,51 40,60 24,51 24,29" fill="rgba(21,101,192,.12)" stroke="#00e5ff" stroke-width="1.4"/>
        <rect x="35" y="39" width="10" height="8" rx="1" fill="#00e5ff" opacity=".9"/>
        <path d="M37 39v-3a3 3 0 0 1 6 0v3" stroke="#00e5ff" stroke-width="1.6" fill="none"/>
        <circle cx="40" cy="43" r="1.2" fill="#03080f"/>
      </svg>
    </div>
    <div class="brand">SECURE<em>CORP</em></div>
    <div class="tagline">Enterprise Internal Operations Platform &middot; Build 4.2.1-stable</div>
  </div>
  <div class="card">
    <div class="c-head">// Identity Verification Required</div>
    <div class="alert-box">
      <span>&#9873;</span>
      <span>Restricted &mdash; Authorized personnel only. All access is audited.</span>
    </div>
    <form method="POST">
    <div class="fgroup">
      <label class="flabel">Username</label>
      <input class="finput" name="username" type="text" placeholder="username" autocomplete="off" spellcheck="false"/>
    </div>
    <div class="fgroup">
      <label class="flabel">Password</label>
      <input class="finput" name="password" type="password" placeholder="&bull;&bull;&bull;&bull;&bull;&bull;&bull;&bull;&bull;&bull;&bull;&bull;" autocomplete="off"/>
    </div>
    <div class="errmsg">&#9873; &nbsp;<?php echo $error ?? ''; ?></div>
    <button class="btn" type="submit">AUTHENTICATE</button>
    </form>
    <div class="foot">Access issues? &nbsp;<a href="#">helpdesk@securecorp.internal</a></div>
  </div>
</div>
<div class="ticker">
  <div class="tick-in">
    <span class="ti"><b>&#9670;</b>SECURECORP ENTERPRISE PORTAL &middot; BUILD 4.2.1-STABLE</span>
    <span class="ti"><b>&#9670;</b>ALL SESSIONS ARE MONITORED AND CRYPTOGRAPHICALLY LOGGED</span>
    <span class="ti"><b>&#9670;</b>UNAUTHORIZED ACCESS VIOLATES 18 USC 1030 &mdash; CFAA</span>
    <span class="ti"><b>&#9670;</b>NEXT MAINTENANCE: SAT 2025-02-01 02:00&ndash;04:00 UTC</span>
  </div>
</div>
<script>
(function t(){document.getElementById('btime').textContent=new Date().toISOString().slice(11,19)+' UTC';setTimeout(t,1000);})();
(function(){
  var c=document.getElementById('cvs'),x=c.getContext('2d'),pts=[];
  function r(){c.width=innerWidth;c.height=innerHeight;}r();window.onresize=r;
  for(var i=0;i<70;i++)pts.push({x:Math.random()*innerWidth,y:Math.random()*innerHeight,vx:(Math.random()-.5)*.3,vy:(Math.random()-.5)*.3,r:Math.random()*1.4+.4});
  (function f(){x.clearRect(0,0,c.width,c.height);
    pts.forEach(function(p){p.x+=p.vx;p.y+=p.vy;if(p.x<0||p.x>c.width)p.vx*=-1;if(p.y<0||p.y>c.height)p.vy*=-1;x.beginPath();x.arc(p.x,p.y,p.r,0,6.28);x.fillStyle='rgba(0,180,255,.22)';x.fill();});
    pts.forEach(function(a,i){for(var j=i+1;j<pts.length;j++){var b=pts[j],dx=a.x-b.x,dy=a.y-b.y,d=Math.sqrt(dx*dx+dy*dy);if(d<110){x.beginPath();x.moveTo(a.x,a.y);x.lineTo(b.x,b.y);x.strokeStyle='rgba(0,100,200,'+(1-d/110)*.1+')';x.lineWidth=.6;x.stroke();}}});
    requestAnimationFrame(f);})();
})();
document.addEventListener('keydown',function(e){if(e.key==='Enter')document.querySelector('form').requestSubmit();});
</script>
</body>
</html>
PHPEOF


# ─────────────────────────────────────────
# app.php — Dashboard + LFI (unchanged)
# ─────────────────────────────────────────
cat << 'PHPEOF' > /var/www/html/app.php
<?php
error_reporting(0);
$page = $_GET['page'] ?? '';

if (empty($page)) {
    http_response_code(403);
    echo '<!DOCTYPE html><html><head><meta charset="UTF-8"><title>SecureCorp - Access Denied</title>
    <link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Mono&display=swap" rel="stylesheet">
    <style>body{background:#03080f;color:#3d5a70;font-family:"IBM Plex Mono",monospace;
    display:flex;align-items:center;justify-content:center;height:100vh;flex-direction:column;gap:12px;}
    h2{color:#ff1744;font-size:14px;letter-spacing:4px;}p{font-size:10px;letter-spacing:2px;}</style>
    </head><body><h2>403 - SESSION INVALID</h2><p>TOKEN EXPIRED OR MISSING</p>
    <p><a href="/" style="color:#1565c0">BACK TO LOGIN</a></p></body></html>';
    exit;
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width,initial-scale=1"/>
  <title>SecureCorp - Operations Platform</title>
  <link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Mono:wght@300;400;600&family=Barlow+Condensed:wght@400;600;700&display=swap" rel="stylesheet">
  <style>
    *,*::before,*::after{box-sizing:border-box;margin:0;padding:0}
    :root{--bg:#03080f;--surf:#060d18;--card:#091525;--card2:#0b1c2e;
      --border:#0e2035;--border2:#163052;--cyan:#00e5ff;--blue:#1565c0;
      --green:#00e676;--red:#ff1744;--amber:#ffab00;--purple:#7c4dff;
      --text:#b0cce0;--muted:#3d5a70;--white:#e8f4ff;--sw:220px;}
    html,body{height:100%;background:var(--bg);color:var(--text);font-family:'IBM Plex Mono',monospace;overflow:hidden;}
    body::after{content:'';position:fixed;inset:0;z-index:999;pointer-events:none;
      background:repeating-linear-gradient(0deg,transparent,transparent 3px,rgba(0,0,0,0.06) 3px,rgba(0,0,0,0.06) 4px);}
    .topbar{position:fixed;top:0;left:0;right:0;height:46px;z-index:200;
      background:rgba(3,8,15,.96);border-bottom:1px solid var(--border);
      backdrop-filter:blur(10px);display:flex;align-items:center;padding:0 20px;gap:0;}
    .tb-logo{font-family:'Barlow Condensed',sans-serif;font-size:15px;font-weight:700;
      letter-spacing:5px;color:var(--cyan);white-space:nowrap;}
    .tb-logo em{color:var(--white);font-style:normal;}
    .tb-div{width:1px;height:20px;background:var(--border2);margin:0 18px;flex-shrink:0;}
    .breadcrumb{font-size:10px;letter-spacing:2px;color:var(--muted);white-space:nowrap;}
    .breadcrumb b{color:var(--text);}
    .tb-search{flex:1;max-width:320px;margin:0 auto;position:relative;}
    .tb-search input{width:100%;background:rgba(0,0,0,.4);border:1px solid var(--border);
      border-radius:2px;padding:7px 14px 7px 30px;color:var(--text);
      font-family:'IBM Plex Mono',monospace;font-size:11px;outline:none;transition:border-color .2s;}
    .tb-search input:focus{border-color:var(--blue);}
    .tb-search input::placeholder{color:var(--muted);}
    .s-ico{position:absolute;left:10px;top:50%;transform:translateY(-50%);color:var(--muted);font-size:11px;pointer-events:none;}
    .sdrop{display:none;position:absolute;top:calc(100% + 4px);left:0;right:0;
      background:var(--card);border:1px solid var(--border2);border-radius:2px;z-index:300;}
    .sdrop.open{display:block;}
    .sdi{padding:9px 14px;font-size:11px;cursor:pointer;border-bottom:1px solid var(--border);
      display:flex;align-items:center;gap:10px;transition:background .15s;}
    .sdi:hover{background:var(--card2);}.sdi:last-child{border:none;}
    .stag{font-size:9px;padding:2px 6px;border-radius:1px;margin-left:auto;letter-spacing:1px;}
    .tf{background:rgba(0,229,255,.08);color:var(--cyan);border:1px solid rgba(0,229,255,.15);}
    .tu{background:rgba(0,230,118,.08);color:var(--green);border:1px solid rgba(0,230,118,.15);}
    .ts{background:rgba(255,171,0,.08);color:var(--amber);border:1px solid rgba(255,171,0,.15);}
    .tb-right{display:flex;align-items:center;gap:12px;margin-left:18px;flex-shrink:0;}
    .tb-clock{font-size:10px;letter-spacing:2px;color:var(--muted);}
    .ibtn{position:relative;cursor:pointer;width:30px;height:30px;border-radius:2px;
      background:transparent;border:1px solid var(--border);
      display:flex;align-items:center;justify-content:center;font-size:12px;color:var(--muted);transition:all .2s;}
    .ibtn:hover{border-color:var(--border2);color:var(--text);}
    .ibadge{position:absolute;top:-5px;right:-5px;background:var(--red);color:#fff;
      font-size:8px;width:15px;height:15px;border-radius:50%;display:flex;align-items:center;justify-content:center;font-weight:600;}
    .avatar{width:30px;height:30px;border-radius:50%;background:var(--blue);
      display:flex;align-items:center;justify-content:center;
      font-family:'Barlow Condensed',sans-serif;font-size:12px;font-weight:700;
      color:#fff;cursor:pointer;border:1px solid rgba(0,229,255,.2);}
    .ndrawer{position:fixed;top:46px;right:0;width:310px;height:calc(100vh - 46px);
      background:var(--surf);border-left:1px solid var(--border2);z-index:150;
      transform:translateX(100%);transition:transform .25s ease;overflow-y:auto;}
    .ndrawer.open{transform:none;}
    .nd-head{padding:14px 16px;border-bottom:1px solid var(--border);font-size:10px;
      letter-spacing:3px;color:var(--muted);text-transform:uppercase;display:flex;justify-content:space-between;}
    .nd-head span:last-child{color:var(--red);cursor:pointer;font-size:9px;}
    .ni{padding:13px 16px;border-bottom:1px solid var(--border);cursor:pointer;transition:background .15s;}
    .ni:hover{background:var(--card);}.ni.unread{border-left:2px solid var(--cyan);}
    .ni-row{display:flex;gap:10px;}
    .ni-dot{width:6px;height:6px;border-radius:50%;flex-shrink:0;margin-top:3px;}
    .ni-t{font-size:11px;color:var(--white);margin-bottom:3px;}
    .ni-b{font-size:10px;color:var(--muted);line-height:1.5;}
    .ni-m{font-size:9px;color:var(--muted);margin-top:4px;letter-spacing:1px;}
    .sidebar{position:fixed;left:0;top:46px;bottom:0;width:var(--sw);
      background:var(--surf);border-right:1px solid var(--border);z-index:100;
      transition:transform .25s ease;overflow-y:auto;}
    .sidebar.collapsed{transform:translateX(calc(-1 * var(--sw)));}
    .sb-sec{padding:14px 0;border-bottom:1px solid var(--border);}
    .sb-lbl{padding:0 16px;font-size:9px;letter-spacing:3px;color:var(--muted);text-transform:uppercase;margin-bottom:7px;}
    .sb-item{display:flex;align-items:center;gap:10px;padding:8px 16px;cursor:pointer;
      font-size:12px;letter-spacing:1px;color:var(--text);transition:all .15s;border-left:2px solid transparent;}
    .sb-item:hover{background:rgba(21,101,192,.1);color:var(--white);}
    .sb-item.active{background:rgba(0,229,255,.06);color:var(--cyan);border-left-color:var(--cyan);}
    .sb-ico{width:15px;text-align:center;flex-shrink:0;}
    .sb-pip{margin-left:auto;font-size:9px;padding:1px 5px;border-radius:1px;
      background:rgba(255,171,0,.12);color:var(--amber);border:1px solid rgba(255,171,0,.2);}
    .toggle{position:fixed;top:56px;left:calc(var(--sw) - 10px);z-index:110;
      width:20px;height:20px;background:var(--card);border:1px solid var(--border2);
      border-radius:50%;cursor:pointer;font-size:9px;color:var(--muted);
      display:flex;align-items:center;justify-content:center;transition:left .25s;}
    .toggle.col{left:4px;}
    .main{margin-left:var(--sw);margin-top:46px;height:calc(100vh - 46px);
      overflow-y:auto;padding:22px;transition:margin-left .25s;
      scrollbar-width:thin;scrollbar-color:var(--border2) transparent;}
    .main.exp{margin-left:0;}
    .main::-webkit-scrollbar{width:4px;}
    .main::-webkit-scrollbar-thumb{background:var(--border2);}
    .pg-title{font-family:'Barlow Condensed',sans-serif;font-size:24px;font-weight:700;
      letter-spacing:4px;color:var(--white);text-transform:uppercase;}
    .pg-sub{font-size:9px;letter-spacing:3px;color:var(--muted);margin-top:3px;margin-bottom:22px;}
    .stats{display:grid;grid-template-columns:repeat(4,1fr);gap:12px;margin-bottom:18px;}
    .stat{background:var(--card);border:1px solid var(--border);border-radius:2px;
      padding:16px 18px;position:relative;overflow:hidden;cursor:pointer;transition:border-color .2s,transform .2s;}
    .stat:hover{border-color:var(--border2);transform:translateY(-2px);}
    .stat::before{content:'';position:absolute;top:0;left:0;right:0;height:2px;
      background:linear-gradient(90deg,transparent,var(--ac,var(--blue)),transparent);}
    .sv{font-family:'Barlow Condensed',sans-serif;font-size:28px;font-weight:700;color:var(--white);line-height:1;}
    .sl{font-size:9px;letter-spacing:2px;color:var(--muted);text-transform:uppercase;margin-top:5px;}
    .st{font-size:10px;margin-top:7px;}
    .up{color:var(--green)}.wr{color:var(--amber)}.dn{color:var(--red)}
    .g2{display:grid;grid-template-columns:1fr 1fr;gap:12px;margin-bottom:12px;}
    .g3{display:grid;grid-template-columns:2fr 1fr;gap:12px;margin-bottom:12px;}
    .box{background:var(--card);border:1px solid var(--border);border-radius:2px;padding:16px;}
    .bh{font-size:9px;letter-spacing:3px;color:var(--muted);text-transform:uppercase;
      margin-bottom:12px;display:flex;align-items:center;gap:10px;}
    .bh-line{flex:1;height:1px;background:var(--border);}
    .log{font-size:10px;line-height:1.9;}
    .ll{display:flex;gap:10px;border-bottom:1px solid rgba(14,32,53,.7);padding:3px 0;}
    .ll:last-child{border:none;}
    .lt{color:var(--muted);white-space:nowrap;flex-shrink:0;}
    .lok{color:var(--green)}.lwn{color:var(--amber)}.lfl{color:var(--red)}.lnf{color:var(--cyan)}
    .chart{display:flex;align-items:flex-end;gap:3px;height:56px;margin:8px 0 4px;}
    .cb{flex:1;background:rgba(21,101,192,.25);border-radius:1px 1px 0 0;
      border:1px solid rgba(21,101,192,.35);min-height:3px;transition:height .6s ease,background .2s;}
    .cb:hover,.cb.hi{background:rgba(0,229,255,.35);border-color:rgba(0,229,255,.5);}
    .cl{display:flex;justify-content:space-between;font-size:8px;color:var(--muted);letter-spacing:1px;}
    .utbl{width:100%;border-collapse:collapse;font-size:11px;}
    .utbl th{text-align:left;font-size:9px;letter-spacing:2px;color:var(--muted);padding:0 8px 9px;border-bottom:1px solid var(--border);}
    .utbl td{padding:8px;border-bottom:1px solid rgba(14,32,53,.6);}
    .utbl tr:hover td{background:rgba(21,101,192,.05);}
    .av{width:24px;height:24px;border-radius:50%;background:var(--blue);display:flex;align-items:center;justify-content:center;font-family:'Barlow Condensed',sans-serif;font-size:10px;font-weight:700;color:#fff;}
    .pill{display:inline-block;padding:2px 7px;border-radius:1px;font-size:9px;letter-spacing:1px;font-family:'IBM Plex Mono',monospace;}
    .pg{background:rgba(0,230,118,.08);color:var(--green);border:1px solid rgba(0,230,118,.2);}
    .pr{background:rgba(255,23,68,.08);color:var(--red);border:1px solid rgba(255,23,68,.2);}
    .pb{background:rgba(0,229,255,.08);color:var(--cyan);border:1px solid rgba(0,229,255,.2);}
    .pa{background:rgba(255,171,0,.08);color:var(--amber);border:1px solid rgba(255,171,0,.2);}
    .pm{background:transparent;color:var(--muted);border:1px solid var(--border);}
    .feed-item{display:flex;gap:10px;padding:9px 0;border-bottom:1px solid var(--border);}
    .feed-item:last-child{border:none;}
    .fi-ico{width:26px;height:26px;border-radius:50%;flex-shrink:0;display:flex;align-items:center;justify-content:center;font-size:11px;}
    .fi-t{font-size:11px;color:var(--text);}.fi-m{font-size:9px;color:var(--muted);margin-top:2px;letter-spacing:1px;}
    .hbar-wrap{margin-bottom:11px;}
    .hbar-lbl{display:flex;justify-content:space-between;font-size:10px;color:var(--muted);letter-spacing:1px;margin-bottom:4px;}
    .hbar-lbl span:last-child{color:var(--text);}
    .hbar-track{height:5px;background:var(--border);border-radius:1px;}
    .hbar-fill{height:100%;border-radius:1px;transition:width .8s ease;}
    .overlay{position:fixed;inset:0;background:rgba(0,0,0,.6);z-index:500;
      display:none;align-items:center;justify-content:center;backdrop-filter:blur(4px);}
    .overlay.open{display:flex;}
    .modal{background:var(--card);border:1px solid var(--border2);border-radius:3px;
      width:460px;max-width:90vw;position:relative;animation:mopen .2s ease;}
    @keyframes mopen{from{opacity:0;transform:scale(.96)}to{opacity:1;transform:none}}
    .modal::before{content:'';position:absolute;top:-1px;left:20%;right:20%;height:2px;
      background:linear-gradient(90deg,transparent,var(--cyan),transparent);}
    .mh{padding:16px 20px;border-bottom:1px solid var(--border);display:flex;align-items:center;justify-content:space-between;}
    .mt{font-size:10px;letter-spacing:3px;color:var(--muted);text-transform:uppercase;}
    .mc{cursor:pointer;color:var(--muted);font-size:13px;padding:3px 7px;border-radius:2px;border:1px solid var(--border);transition:all .15s;}
    .mc:hover{color:var(--red);border-color:rgba(255,23,68,.3);}
    .mb{padding:20px;}.mb p{font-size:11px;line-height:1.8;color:var(--text);margin-bottom:8px;}
    .mf{padding:12px 20px;border-top:1px solid var(--border);display:flex;justify-content:flex-end;gap:10px;}
    .mbtn{padding:7px 16px;border-radius:2px;font-family:'Barlow Condensed',sans-serif;font-size:13px;font-weight:600;letter-spacing:2px;cursor:pointer;transition:all .2s;}
    .mbtn-c{background:transparent;border:1px solid var(--border2);color:var(--muted);}
    .mbtn-c:hover{border-color:var(--text);color:var(--text);}
    .mbtn-o{background:var(--blue);border:1px solid #1976d2;color:#fff;}
    .mbtn-o:hover{box-shadow:0 0 16px rgba(0,229,255,.2);}
  </style>
</head>
<body>
<div class="topbar">
  <div class="tb-logo">SECURE<em>CORP</em></div>
  <div class="tb-div"></div>
  <div class="breadcrumb">OPERATIONS <b>/ DASHBOARD</b></div>
  <div class="tb-div"></div>
  <div class="tb-search">
    <span class="s-ico">&#8981;</span>
    <input type="text" id="sIn" placeholder="Search files, users, logs..." autocomplete="off"
      oninput="onSrch(this.value)" onfocus="sDrop(1)" onblur="sDrop(0)"/>
    <div class="sdrop" id="sDrop"></div>
  </div>
  <div class="tb-right">
    <div class="tb-clock" id="clock">--:--:-- UTC</div>
    <div class="ibtn" onclick="openM('m-alert')">&#9873;<span class="ibadge">3</span></div>
    <div class="ibtn" onclick="togN()" id="nBtn">&#128276;<span class="ibadge" id="nb">5</span></div>
    <div class="avatar" onclick="openM('m-user')">AD</div>
  </div>
</div>
<div class="toggle" id="togBtn" onclick="togSB()">&#9664;</div>
<div class="sidebar" id="sb">
  <div class="sb-sec">
    <div class="sb-lbl">Core</div>
    <div class="sb-item active"><span class="sb-ico">&#11041;</span>Dashboard</div>
    <div class="sb-item" onclick="openM('m-alert')"><span class="sb-ico">&#9647;</span>File Manager</div>
    <div class="sb-item"><span class="sb-ico">&#9638;</span>Reports<span class="sb-pip">NEW</span></div>
    <div class="sb-item"><span class="sb-ico">&#9672;</span>Analytics</div>
  </div>
  <div class="sb-sec">
    <div class="sb-lbl">System</div>
    <div class="sb-item"><span class="sb-ico">&#9639;</span>User Management</div>
    <div class="sb-item"><span class="sb-ico">&#9635;</span>Audit Logs<span class="sb-pip">3</span></div>
    <div class="sb-item"><span class="sb-ico">&#9677;</span>Network Monitor</div>
    <div class="sb-item"><span class="sb-ico">&#11042;</span>Config</div>
  </div>
  <div class="sb-sec">
    <div class="sb-lbl">Admin</div>
    <div class="sb-item"><span class="sb-ico">&#9881;</span>Settings</div>
    <div class="sb-item"><span class="sb-ico">&#8617;</span>Sign Out</div>
  </div>
</div>
<div class="main" id="main">
  <div class="pg-title">Operations Dashboard</div>
  <div class="pg-sub">// LIVE VIEW &middot; NODE SC-PROD-01 &middot; SYNC: <span id="sync">--:--:--</span> UTC &middot; USER: <span style="color:var(--cyan)">admin</span> [L4]</div>
  <div class="stats">
    <div class="stat" style="--ac:var(--cyan)" onclick="openM('m-stat')">
      <div class="sv" id="sv1">0</div><div class="sl">Active Sessions</div><div class="st up">&#8593; 12 since last hour</div>
    </div>
    <div class="stat" style="--ac:var(--green)" onclick="openM('m-stat')">
      <div class="sv" id="sv2">0<span style="font-size:14px">%</span></div><div class="sl">System Uptime</div><div class="st up">&#8593; Stable &middot; 43d 6h</div>
    </div>
    <div class="stat" style="--ac:var(--red)" onclick="openM('m-alert')">
      <div class="sv wr" id="sv3">0</div><div class="sl">Security Alerts</div><div class="st wr">&#9888; Requires Review</div>
    </div>
    <div class="stat" style="--ac:var(--purple)" onclick="openM('m-stat')">
      <div class="sv" id="sv4">0</div><div class="sl">GB Processed Today</div><div class="st up">&#8593; 12% vs yesterday</div>
    </div>
  </div>
  <div class="g3">
    <div class="box">
      <div class="bh">// Network Traffic (24h) <div class="bh-line"></div></div>
      <div class="chart" id="chartBars"></div>
      <div class="cl"><span>00:00</span><span>06:00</span><span>12:00</span><span>18:00</span><span>NOW</span></div>
    </div>
    <div class="box">
      <div class="bh">// Live Activity <div class="bh-line"></div></div>
      <div id="actFeed"></div>
    </div>
  </div>
  <div class="g2">
    <div class="box">
      <div class="bh">// Authentication Events <div class="bh-line"></div></div>
      <div class="log" id="authLog">
        <div class="ll"><span class="lt">08:41:02</span><span class="lok">OK&nbsp;&nbsp;</span><span>admin login &mdash; 10.0.0.12</span></div>
        <div class="ll"><span class="lt">08:39:17</span><span class="lfl">FAIL</span><span>unknown &mdash; 192.168.1.44</span></div>
        <div class="ll"><span class="lt">08:38:55</span><span class="lok">OK&nbsp;&nbsp;</span><span>dev login &mdash; 10.0.0.8</span></div>
        <div class="ll"><span class="lt">08:35:03</span><span class="lwn">WARN</span><span>brute force &mdash; 10.0.0.99</span></div>
        <div class="ll"><span class="lt">08:30:11</span><span class="lok">OK&nbsp;&nbsp;</span><span>sysadmin login &mdash; 10.0.0.2</span></div>
        <div class="ll"><span class="lt">08:22:49</span><span class="lfl">FAIL</span><span>root attempt &mdash; 203.0.113.5</span></div>
        <div class="ll"><span class="lt">08:15:44</span><span class="lok">OK&nbsp;&nbsp;</span><span>dev login &mdash; 10.0.0.8</span></div>
      </div>
    </div>
    <div class="box">
      <div class="bh">// User Directory (L4) <div class="bh-line"></div></div>
      <table class="utbl">
        <thead><tr><th></th><th>USER</th><th>ROLE</th><th>STATUS</th></tr></thead>
        <tbody>
          <tr onclick="openM('m-user')" style="cursor:pointer"><td><div class="av">AD</div></td><td>admin</td><td><span class="pill pb">ROOT</span></td><td><span class="pill pg">ACTIVE</span></td></tr>
          <tr onclick="openM('m-user')" style="cursor:pointer"><td><div class="av" style="background:#1a4060">DV</div></td><td>dev</td><td><span class="pill pa">SHELL</span></td><td><span class="pill pg">ACTIVE</span></td></tr>
          <tr onclick="openM('m-user')" style="cursor:pointer"><td><div class="av" style="background:#2a1a60">JM</div></td><td>j.morrison</td><td><span class="pill pm">ANALYST</span></td><td><span class="pill pg">ACTIVE</span></td></tr>
          <tr onclick="openM('m-user')" style="cursor:pointer"><td><div class="av" style="background:#3a0a0a">WG</div></td><td>w.garcia</td><td><span class="pill pm">AUDIT</span></td><td><span class="pill pr">LOCKED</span></td></tr>
        </tbody>
      </table>
    </div>
  </div>
  <div class="g2">
    <div class="box">
      <div class="bh">// System Health <div class="bh-line"></div></div>
      <div id="health"></div>
    </div>
    <div class="box">
      <div class="bh">// Recent File Operations <div class="bh-line"></div></div>
      <div class="log">
        <div class="ll"><span class="lt">08:40:01</span><span class="lnf">READ&nbsp;</span><span>/var/log/syslog</span></div>
        <div class="ll"><span class="lt">08:38:22</span><span class="lok">WRITE</span><span>/tmp/backup.tar.gz</span></div>
        <div class="ll"><span class="lt">08:35:10</span><span class="lnf">READ&nbsp;</span><span>/etc/passwd</span></div>
        <div class="ll"><span class="lt">08:33:04</span><span class="lwn">EXEC&nbsp;</span><span>/usr/local/bin/backup.sh</span></div>
        <div class="ll"><span class="lt">08:30:55</span><span class="lnf">READ&nbsp;</span><span>/home/dev/README.txt</span></div>
        <div class="ll"><span class="lt">08:28:14</span><span class="lok">WRITE</span><span>/var/log/auth.log</span></div>
      </div>
    </div>
  </div>
</div>
<div class="ndrawer" id="nDrawer">
  <div class="nd-head"><span>NOTIFICATIONS (5)</span><span onclick="clearN()">CLEAR ALL</span></div>
  <div class="ni unread"><div class="ni-row"><div class="ni-dot" style="background:var(--red)"></div><div><div class="ni-t">Critical: Brute Force Detected</div><div class="ni-b">10.0.0.99 attempted 48 logins on admin. Auto-blocked.</div><div class="ni-m">08:35:03 UTC</div></div></div></div>
  <div class="ni unread"><div class="ni-row"><div class="ni-dot" style="background:var(--amber)"></div><div><div class="ni-t">Warning: Unusual File Access</div><div class="ni-b">User 'dev' read /etc/passwd outside maintenance window.</div><div class="ni-m">08:35:10 UTC</div></div></div></div>
 <div class="ni unread"><div class="ni-row"><div class="ni-dot" style="background:var(--amber)"></div><div><div class="ni-t">Warning: hidden secrets with credentials etc.</div><div class="ni-b">Us
 <div class="ni unread"><div class="ni-row"><div class="ni-dot" style="background:var(--amber)"></div><div><div class="ni-t">Warning: External Login Attempt</div><div class="ni-b">Root login attempted from 203.0.113.5. Blocked.</div><div class="ni-m">08:22:49 UTC</div></div></div></div>
  <div class="ni"><div class="ni-row"><div class="ni-dot" style="background:var(--blue)"></div><div><div class="ni-t">Info: Scheduled Backup Ran</div><div class="ni-b">backup.sh completed. Output: /tmp/backup.tar.gz</div><div class="ni-m">08:33:04 UTC</div></div></div></div>
  <div class="ni"><div class="ni-row"><div class="ni-dot" style="background:var(--green)"></div><div><div class="ni-t">Info: SSL Certificate Renewed</div><div class="ni-b">TLS cert for *.securecorp.internal renewed.</div><div class="ni-m">07:00:00 UTC</div></div></div></div>
</div>
<div class="overlay" id="m-alert" onclick="closeM('m-alert')">
  <div class="modal" onclick="event.stopPropagation()">
    <div class="mh"><div class="mt">// Security Alerts</div><div class="mc" onclick="closeM('m-alert')">&#10005;</div></div>
    <div class="mb">
      <p><span style="color:var(--red)">CRITICAL</span> &mdash; Brute force from 10.0.0.99 (48 attempts, auto-blocked)</p>
      <p><span style="color:var(--amber)">WARNING</span> &mdash; dev read /etc/passwd outside maintenance window</p>
      <p><span style="color:var(--amber)">WARNING</span> &mdash; Root login attempt from 203.0.113.5</p>
      <p style="color:var(--muted);font-size:10px">Ticket INC-2024-0138 created. Assigned to SEC-OPS.</p>
    </div>
    <div class="mf"><button class="mbtn mbtn-c" onclick="closeM('m-alert')">DISMISS</button><button class="mbtn mbtn-o" onclick="closeM('m-alert')">ACKNOWLEDGE</button></div>
  </div>
</div>
<div class="overlay" id="m-user" onclick="closeM('m-user')">
  <div class="modal" onclick="event.stopPropagation()">
    <div class="mh"><div class="mt">// User Profile</div><div class="mc" onclick="closeM('m-user')">&#10005;</div></div>
    <div class="mb">
      <p><b style="color:var(--cyan)">Username:</b> &nbsp;admin</p>
      <p><b style="color:var(--cyan)">Clearance:</b> &nbsp;Level 4 &mdash; Full Access</p>
      <p><b style="color:var(--cyan)">Last Login:</b> &nbsp;08:41:02 UTC from 10.0.0.12</p>
      <p><b style="color:var(--cyan)">Groups:</b> &nbsp;sudo, adm, www-data, shadow</p>
    </div>
    <div class="mf"><button class="mbtn mbtn-c" onclick="closeM('m-user')">CLOSE</button><button class="mbtn mbtn-o" onclick="closeM('m-user')">MANAGE</button></div>
  </div>
</div>
<div class="overlay" id="m-stat" onclick="closeM('m-stat')">
  <div class="modal" onclick="event.stopPropagation()">
    <div class="mh"><div class="mt">// Metric Details</div><div class="mc" onclick="closeM('m-stat')">&#10005;</div></div>
    <div class="mb"><p>Detailed analytics available in the <b style="color:var(--cyan)">Reports</b> module.</p><p>Data retained 90 days per policy SEC-POL-14.</p></div>
    <div class="mf"><button class="mbtn mbtn-c" onclick="closeM('m-stat')">CLOSE</button><button class="mbtn mbtn-o" onclick="closeM('m-stat')">GO TO REPORTS</button></div>
  </div>
</div>
<script>
(function t(){var s=new Date().toISOString().slice(11,19)+' UTC';
  document.getElementById('clock').textContent=s;document.getElementById('sync').textContent=s;setTimeout(t,1000);})();
var tgts={sv1:247,sv2:99,sv3:3,sv4:88};
Object.keys(tgts).forEach(function(id){
  var el=document.getElementById(id),t=tgts[id],c=0,step=Math.ceil(t/40);
  var iv=setInterval(function(){c=Math.min(c+step,t);
    el.innerHTML=id==='sv2'?c+'<span style="font-size:14px">%</span>':c;
    if(c>=t)clearInterval(iv);},30);});
var vals=[12,28,18,45,62,38,55,70,49,66,80,72,58,44,52,68,85,74,90,78,65,88,92,96];
var cb=document.getElementById('chartBars'),mx=Math.max.apply(null,vals);
vals.forEach(function(v,i){var b=document.createElement('div');
  b.className='cb'+(i===vals.length-1?' hi':'');b.style.height='0';cb.appendChild(b);
  setTimeout(function(){b.style.height=Math.round(v/mx*52)+'px';},i*16);});
[{l:'CPU Usage',v:42,c:'var(--cyan)'},{l:'Memory',v:67,c:'var(--amber)'},
 {l:'Disk I/O',v:23,c:'var(--green)'},{l:'Net Throughput',v:81,c:'var(--purple)'}
].forEach(function(h){
  var w=document.createElement('div');w.className='hbar-wrap';
  var id='hb'+h.l.replace(/ /g,'');
  w.innerHTML='<div class="hbar-lbl"><span>'+h.l+'</span><span>'+h.v+'%</span></div>'
    +'<div class="hbar-track"><div class="hbar-fill" id="'+id+'" style="width:0;background:'+h.c+'"></div></div>';
  document.getElementById('health').appendChild(w);
  setTimeout(function(){document.getElementById(id).style.width=h.v+'%';},200);});
[{i:'&#128272;',bg:'rgba(0,229,255,.1)',t:'admin authenticated from 10.0.0.12',m:'08:41:02'},
 {i:'&#128194;',bg:'rgba(255,171,0,.1)',t:'backup.sh executed by root',m:'08:33:04'},
 {i:'&#9888;',bg:'rgba(255,23,68,.1)',t:'Brute force alert: 10.0.0.99',m:'08:35:03'},
 {i:'&#128100;',bg:'rgba(0,230,118,.1)',t:'dev session established',m:'08:38:55'},
 {i:'&#128270;',bg:'rgba(124,77,255,.1)',t:'Audit scan completed on /home',m:'08:20:00'},
].forEach(function(e,i){
  var d=document.createElement('div');d.className='feed-item';
  d.style.cssText='opacity:0;transition:opacity .4s ease '+(.1+i*.1)+'s';
  d.innerHTML='<div class="fi-ico" style="background:'+e.bg+'">'+e.i+'</div>'
    +'<div><div class="fi-t">'+e.t+'</div><div class="fi-m">'+e.m+' UTC</div></div>';
  document.getElementById('actFeed').appendChild(d);
  setTimeout(function(){d.style.opacity='1';},50);});
var mock=[
  {i:'&#128196;',t:'/var/log/auth.log',cls:'tf',tag:'FILE'},
  {i:'&#128196;',t:'/etc/passwd',cls:'tf',tag:'FILE'},
  {i:'&#128196;',t:'/etc/.iaf',cls:'tf',tag:'FILE'},
  {i:'&#128100;',t:'dev (shell access)',cls:'tu',tag:'USER'},
  {i:'&#128100;',t:'j.morrison (analyst)',cls:'tu',tag:'USER'},
  {i:'&#9881;',t:'backup.sh (cron)',cls:'ts',tag:'SYS'},
];
function onSrch(q){var d=document.getElementById('sDrop');d.innerHTML='';
  if(!q){d.classList.remove('open');return;}
  var r=mock.filter(function(x){return x.t.toLowerCase().indexOf(q.toLowerCase())>-1;});
  if(!r.length)d.innerHTML='<div class="sdi" style="color:var(--muted)">No results</div>';
  else r.forEach(function(x){var el=document.createElement('div');el.className='sdi';
    el.innerHTML=x.i+' '+x.t+'<span class="stag '+x.cls+'">'+x.tag+'</span>';
    el.onmousedown=function(){document.getElementById('sIn').value=x.t;d.classList.remove('open');};
    d.appendChild(el);});
  d.classList.add('open');}
function sDrop(on){setTimeout(function(){document.getElementById('sDrop').classList[on?'add':'remove']('open');},on?0:150);}
var sbOpen=true;
function togSB(){sbOpen=!sbOpen;
  document.getElementById('sb').classList.toggle('collapsed',!sbOpen);
  document.getElementById('main').classList.toggle('exp',!sbOpen);
  var t=document.getElementById('togBtn');t.innerHTML=sbOpen?'&#9664;':'&#9654;';t.classList.toggle('col',!sbOpen);}
function togN(){document.getElementById('nDrawer').classList.toggle('open');}
function clearN(){document.querySelectorAll('.ni.unread').forEach(function(e){e.classList.remove('unread');});
  var nb=document.getElementById('nb');nb.textContent='0';nb.style.display='none';}
function openM(id){document.getElementById(id).classList.add('open');}
function closeM(id){document.getElementById(id).classList.remove('open');}
document.addEventListener('keydown',function(e){if(e.key==='Escape')
  document.querySelectorAll('.overlay.open').forEach(function(o){o.classList.remove('open');});});
var ll=[['INFO','session heartbeat - 10.0.0.12'],['OK  ','keep-alive - 10.0.0.8'],
  ['INFO','audit tick - /tmp'],['WARN','high mem: apache2']],li=0;
setInterval(function(){var e=ll[li++%ll.length],log=document.getElementById('authLog');
  var t=new Date().toISOString().slice(11,19);
  var cls=e[0].trim()==='OK'?'lok':e[0].trim()==='WARN'?'lwn':'lnf';
  var r=document.createElement('div');r.className='ll';
  r.innerHTML='<span class="lt">'+t+'</span><span class="'+cls+'">'+e[0]+'</span><span>'+e[1]+'</span>';
  log.insertBefore(r,log.firstChild);if(log.children.length>10)log.removeChild(log.lastChild);},8000);
</script>
<?php 
// LFI vulnerability: direct include with no sanitization
if (!empty($page)) {
    @include($page);
}
?>
</body>
</html>
PHPEOF


# ─────────────────────────────────────────
# 🔧 KEY FIX: Use .txt extension so file displays as source
# ─────────────────────────────────────────
echo "[*] Creating credential file in /etc/.iaf/..."
mkdir -p /etc/.secrets

# 🔧 CRITICAL: Use .txt extension so include() displays source, not executes
cat << 'EOF' > /etc/.secrets/credentials.txt
# SecureCorp Internal - Database Credentials
# Location: /etc/.secrets/credentials.txt
# Access: Requires path traversal via LFI

# SSH Credentials for 'dev' user:
username: dev
password: dev@123

# Database config (for reference):
db_host=localhost
db_name=securecorp
db_user=dev
db_pass=dev@123
EOF

# Make credentials.txt readable by www-data
chmod 644 /etc/.secrets/credentials.txt
chmod 755 /etc/.secrets

# ─────────────────────────────────────────
# Finalize web files
# ─────────────────────────────────────────
echo "<?php /* Home page loaded */ ?>" > /var/www/html/pages/home.php

cat << 'EOF' > /var/www/html/.htaccess
Options -Indexes
EOF

# Fix web directory permissions
chown -R www-data:www-data /var/www/html/
chmod 644 /var/www/html/app.php
chmod 644 /var/www/html/index.php

# Restart Apache
service apache2 restart

echo ""
echo "====================================================="
echo "  SecureCorp LFI Web Lab - FINAL WORKING VERSION"
echo "====================================================="
echo "  URL   : http://$(hostname -I | awk '{print $1}')/"
echo "  Login : admin / admin@123"
echo "-----------------------------------------------------"
echo "  ✅ LFI TESTS (path traversal required):"
echo "     • ../../../etc/passwd              → System users"
echo "     • ../../../etc/.iaf/credentials.txt → Credentials! 🎯"
echo "     • pages/home.php                   → Home fragment"
echo "-----------------------------------------------------"
echo "  SSH Creds (from credentials.txt): dev / dev@123"
echo "  PrivEsc: PATH hijack on /usr/local/bin/backup.sh"
echo "=====================================================" 
