// The public QR welcome page: choose Visitor or Monthly partner, fill in the
// form, review, submit, thank-you. One self-contained document (no fonts,
// scripts or images from anywhere else), in the Awaken Reach look.
// Keep backticks and dollar-brace out of the markup below: it is one
// String.raw template.

export const welcomePage = String.raw`<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<meta name="theme-color" content="#0F766E">
<meta name="robots" content="noindex">
<title>Welcome to Awaken City Church</title>
<style>
  :root {
    --bg: #FFFFFF; --ink: #12201D; --muted: #5A6663; --accent: #0F766E; --accent-ink: #0B4F49;
    --tint: #E6F2EF; --tint2: #F0F6F4; --soft: #F6F8F7; --rule: #EDF1F0; --error: #A8361D; --error-bg: #FDEEE9;
  }
  * { box-sizing: border-box; }
  html, body { margin: 0; background: var(--bg); color: var(--ink);
    font: 17px/1.45 system-ui, -apple-system, "Segoe UI", Roboto, sans-serif; -webkit-text-size-adjust: 100%; }
  main { max-width: 480px; margin: 0 auto; padding: max(20px, env(safe-area-inset-top)) 20px 32px; }
  .brand { text-align: center; font-weight: 800; letter-spacing: .06em; font-size: 14px; color: var(--accent-ink); margin: 4px 0 18px; }
  .logo { display: block; margin: 0 auto 8px; width: 56px; height: 56px; }
  h1 { font-size: 30px; line-height: 1.15; margin: 0 0 8px; letter-spacing: -.01em; }
  h1.center { text-align: center; }
  p.lead { color: var(--muted); margin: 0 0 22px; }
  .step { display: none; }
  .step.on { display: block; }
  .choice { display: flex; align-items: center; gap: 14px; width: 100%; padding: 18px 16px; margin: 0 0 12px;
    border: 2px solid transparent; border-radius: 16px; background: var(--tint2); color: var(--ink);
    font: inherit; font-weight: 700; text-align: left; cursor: pointer; }
  .choice svg { flex: none; width: 30px; height: 30px; color: var(--accent-ink); }
  .choice span { flex: 1; }
  .choice .dot { width: 24px; height: 24px; border-radius: 50%; border: 2px solid var(--muted); flex: none; }
  .choice[aria-checked="true"] { border-color: var(--accent); background: var(--tint); }
  .choice[aria-checked="true"] .dot { border-color: var(--accent); background: var(--accent);
    box-shadow: inset 0 0 0 4px var(--tint); }
  label.field { display: block; font-weight: 600; margin: 16px 0 6px; }
  .hint { font-weight: 400; color: var(--muted); }
  input[type=text], input[type=tel], select { width: 100%; padding: 14px; font: inherit; color: var(--ink);
    border: 1.5px solid #CFD7D5; border-radius: 12px; background: #fff; }
  input:focus, select:focus, button:focus-visible { outline: 3px solid rgba(15,118,110,.35); outline-offset: 1px; border-color: var(--accent); }
  .row { display: flex; gap: 10px; }
  .row > * { flex: 1; }
  .check { display: flex; gap: 12px; align-items: flex-start; padding: 14px; margin: 12px 0 0; background: var(--soft);
    border-radius: 12px; cursor: pointer; }
  .check input { width: 22px; height: 22px; margin: 2px 0 0; accent-color: var(--accent); flex: none; }
  .check b { display: block; }
  .check small { color: var(--muted); font-size: 15px; }
  .seg { display: flex; gap: 10px; margin-top: 6px; }
  .seg button, .chips button { flex: 1; padding: 13px 10px; font: inherit; font-weight: 700; border-radius: 12px;
    border: 1.5px solid #CFD7D5; background: #fff; color: var(--ink); cursor: pointer; }
  .seg button[aria-pressed="true"], .chips button[aria-pressed="true"] { background: var(--accent); border-color: var(--accent); color: #fff; }
  .chips { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; margin-top: 6px; }
  .chips .wide { grid-column: 1 / -1; }
  .note { margin-top: 10px; padding: 10px 12px; border-radius: 10px; background: var(--tint2); color: var(--accent-ink); font-size: 15px; }
  .primary { display: block; width: 100%; margin-top: 26px; padding: 16px; font: inherit; font-weight: 800; color: #fff;
    background: var(--accent); border: 0; border-radius: 999px; cursor: pointer; min-height: 54px; }
  .primary[disabled] { opacity: .6; }
  .back { display: block; margin: 14px auto 0; background: none; border: 0; color: var(--accent-ink); font: inherit; font-weight: 700; padding: 10px; cursor: pointer; }
  .error { display: none; margin-top: 16px; padding: 12px 14px; border-radius: 12px; background: var(--error-bg); color: var(--error); }
  .error.on { display: block; }
  dl { margin: 0; border-top: 1px solid var(--rule); }
  dl div { display: flex; justify-content: space-between; gap: 16px; padding: 13px 0; border-bottom: 1px solid var(--rule); }
  dt { color: var(--muted); }
  dd { margin: 0; font-weight: 700; text-align: right; }
  .done { text-align: center; padding-top: 30px; }
  .done .tick { width: 84px; height: 84px; margin: 0 auto 18px; border-radius: 50%; background: var(--accent); color: #fff;
    display: grid; place-items: center; }
  .code { margin: 26px auto 0; max-width: 300px; padding: 18px; border: 1px solid var(--rule); border-radius: 18px; }
  .code-label { margin: 0 0 10px; font-weight: 700; }
  .code img { display: block; margin: 0 auto; width: 200px; height: 200px; }
  .code-text { margin: 10px 0 4px; font-size: 26px; font-weight: 800; letter-spacing: .18em; }
  .code-hint { margin: 0; color: var(--muted); font-size: 14px; }
  .hp { position: absolute; left: -9999px; width: 1px; height: 1px; overflow: hidden; }
  [hidden] { display: none !important; }
</style>
</head>
<body>
<main>
  <svg class="logo" viewBox="0 0 56 56" fill="none" stroke="#0F766E" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
    <path d="M28 6v14M22 12h12"/><path d="M8 34 28 20l20 14"/><path d="M14 30v18h28V30"/><path d="M24 48V38a4 4 0 0 1 8 0v10"/>
  </svg>
  <div class="brand">AWAKEN CITY CHURCH</div>

  <form id="f" novalidate>
    <input class="hp" type="text" name="website" tabindex="-1" autocomplete="off" aria-hidden="true">
    <input type="hidden" name="team" value="">

    <section class="step on" id="s-choose">
      <h1 class="center">Welcome to Awaken City Church</h1>
      <p class="lead" style="text-align:center">We're glad you're here. How would you like to connect?</p>
      <div role="radiogroup" aria-label="Register as">
        <button type="button" class="choice" role="radio" aria-checked="true" data-kind="visitor">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/></svg>
          <span>Visitor</span><i class="dot"></i>
        </button>
        <button type="button" class="choice" role="radio" aria-checked="false" data-kind="partner">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="m11 17 2 2a1 1 0 1 0 3-3"/><path d="m14 14 2.5 2.5a1 1 0 1 0 3-3l-3.88-3.88a3 3 0 0 0-4.24 0l-.88.88a1 1 0 1 1-3-3l2.81-2.81a5.79 5.79 0 0 1 7.06-.87l.47.28a2 2 0 0 0 1.42.25L21 4"/><path d="m21 3 1 11h-2"/><path d="M3 3 2 14l6.5 6.5a1 1 0 1 0 3-3"/><path d="M3 4h8"/></svg>
          <span>Monthly partner</span><i class="dot"></i>
        </button>
      </div>
      <button type="button" class="primary" data-go="form">Continue</button>
    </section>

    <section class="step" id="s-form">
      <h1 id="form-title">Register</h1>
      <label class="field" for="name">Full name</label>
      <input id="name" name="name" type="text" autocomplete="name" maxlength="80" required>
      <label class="field" for="phone">Phone number</label>
      <input id="phone" name="phone" type="tel" inputmode="tel" autocomplete="tel" placeholder="081 234 5678" required>
      <label class="field">Birthday <span class="hint">(optional)</span></label>
      <div class="row">
        <select id="bday" name="birthDay" aria-label="Birthday day"><option value="">Day</option></select>
        <select id="bmonth" name="birthMonth" aria-label="Birthday month"><option value="">Month</option></select>
      </div>

      <div data-for="visitor">
        <label class="check"><input type="checkbox" name="welcomeOk" checked><span><b>Welcome SMS</b><small>Thank you and next steps</small></span></label>
        <label class="check"><input type="checkbox" name="inviteOk" checked><span><b>Sunday invitation</b><small>Service details and reminder</small></span></label>
      </div>

      <div data-for="partner" hidden>
        <label class="field">How would you like to give?</label>
        <div class="seg" role="group" aria-label="How you give">
          <button type="button" data-type="monthly" aria-pressed="true">Monthly partner</button>
          <button type="button" data-type="once" aria-pressed="false">One-time gift</button>
        </div>
        <label class="field" id="amount-label">Choose your monthly pledge</label>
        <div class="chips" role="group" aria-labelledby="amount-label">
          <button type="button" data-amount="100" aria-pressed="false">N$100</button>
          <button type="button" data-amount="200" aria-pressed="false">N$200</button>
          <button type="button" data-amount="300" aria-pressed="true">N$300</button>
          <button type="button" data-amount="500" aria-pressed="false">N$500</button>
          <button type="button" class="wide" data-amount="other" aria-pressed="false">Other amount</button>
        </div>
        <div id="other-wrap" hidden>
          <label class="field" for="other">Amount (N$)</label>
          <input id="other" type="text" inputmode="decimal" placeholder="e.g. 250">
        </div>
        <div class="note">No money taken. This records your pledge.</div>
        <div id="monthly-only">
          <label class="field" for="pday">Reminder date</label>
          <select id="pday"></select>
          <label class="check"><input type="checkbox" name="textsOk" checked><span><b>I agree to monthly SMS.</b><small>A friendly reminder on your date</small></span></label>
        </div>
      </div>

      <div class="error" id="form-error" role="alert"></div>
      <button type="button" class="primary" data-go="review">Review</button>
      <button type="button" class="back" data-go="choose">Back</button>
    </section>

    <section class="step" id="s-review">
      <h1>Review</h1>
      <p class="lead">Please check your details.</p>
      <dl id="summary"></dl>
      <div class="error" id="send-error" role="alert"></div>
      <button type="submit" class="primary" id="submit">Submit</button>
      <button type="button" class="back" data-go="form">Edit</button>
    </section>

    <section class="step done" id="s-done" aria-live="polite">
      <div class="tick"><svg width="44" height="44" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="3" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12.5 10 17l9-10"/></svg></div>
      <h1 id="done-title">Thank you!</h1>
      <p class="lead">Welcome to Awaken City Church.</p>
      <div class="code" id="code-box" hidden>
        <p class="code-label">Your check-in code</p>
        <img id="code-qr" alt="" width="200" height="200">
        <p class="code-text" id="code-text"></p>
        <p class="code-hint">Show it at the welcome desk on Sunday. A screenshot works too.</p>
      </div>
    </section>
  </form>
</main>
<script>
(function () {
  var MONTHS = ['January','February','March','April','May','June','July','August','September','October','November','December'];
  var state = { kind: 'visitor', type: 'monthly', amount: '300' };
  var f = document.getElementById('f');
  var $ = function (s) { return document.querySelector(s); };
  var $$ = function (s) { return Array.prototype.slice.call(document.querySelectorAll(s)); };

  var bday = $('#bday'), bmonth = $('#bmonth'), pday = $('#pday');
  for (var d = 1; d <= 31; d++) bday.add(new Option(String(d), String(d)));
  MONTHS.forEach(function (m, i) { bmonth.add(new Option(m, String(i + 1))); });
  function ordinal(n) { var s = ['th','st','nd','rd'], v = n % 100; return n + (s[(v - 20) % 10] || s[v] || s[0]); }
  for (var p = 1; p <= 28; p++) pday.add(new Option(ordinal(p), String(p)));
  pday.add(new Option('Last day of the month', '31'));
  pday.value = '25';

  function show(id) {
    $$('.step').forEach(function (s) { s.classList.toggle('on', s.id === 's-' + id); });
    window.scrollTo(0, 0);
  }
  function press(group, attr, value) {
    $$(group + ' button').forEach(function (b) { b.setAttribute('aria-pressed', String(b.getAttribute(attr) === value)); });
  }
  function sync() {
    var partner = state.kind === 'partner';
    $('#form-title').textContent = partner ? 'Become a partner' : 'Register';
    $$('[data-for]').forEach(function (el) { el.hidden = el.getAttribute('data-for') !== state.kind; });
    $('#monthly-only').hidden = state.type !== 'monthly';
    $('#amount-label').textContent = state.type === 'monthly' ? 'Choose your monthly pledge' : 'Choose your gift';
    $('#other-wrap').hidden = state.amount !== 'other';
  }

  $$('.choice').forEach(function (b) {
    b.addEventListener('click', function () {
      state.kind = b.getAttribute('data-kind');
      $$('.choice').forEach(function (c) { c.setAttribute('aria-checked', String(c === b)); });
      sync();
    });
  });
  $$('.seg button').forEach(function (b) {
    b.addEventListener('click', function () { state.type = b.getAttribute('data-type'); press('.seg', 'data-type', state.type); sync(); });
  });
  $$('.chips button').forEach(function (b) {
    b.addEventListener('click', function () { state.amount = b.getAttribute('data-amount'); press('.chips', 'data-amount', state.amount); sync(); });
  });

  function cents() {
    if (state.kind !== 'partner') return null;
    var raw = state.amount === 'other' ? $('#other').value.replace(/[^0-9.]/g, '') : state.amount;
    if (!raw) return null;
    var n = Math.round(parseFloat(raw) * 100);
    return isFinite(n) && n >= 0 ? n : null;
  }
  function money(c) {
    var s = (c / 100).toFixed(c % 100 ? 2 : 0);
    return 'N$' + s.replace(/\B(?=(\d{3})+(?!\d))/g, ',');
  }
  function payload() {
    var data = {
      kind: state.kind,
      name: f.name.value.trim(),
      phone: f.phone.value.trim(),
      birthDay: bday.value ? Number(bday.value) : null,
      birthMonth: bmonth.value ? Number(bmonth.value) : null,
      website: f.website.value,
      team: f.team.value || undefined
    };
    if (state.kind === 'visitor') {
      data.welcomeOk = f.welcomeOk.checked;
      data.inviteOk = f.inviteOk.checked;
    } else {
      data.partnerType = state.type;
      data.pledgeCents = cents();
      if (state.type === 'monthly') { data.pledgeDay = Number(pday.value); data.textsOk = f.textsOk.checked; }
    }
    return data;
  }
  function problem(d) {
    if (!d.name) return 'Please enter your full name.';
    var digits = d.phone.replace(/\D/g, '');
    if (digits.length < 9) return 'Please enter a valid phone number, like 081 234 5678.';
    if ((d.birthDay === null) !== (d.birthMonth === null)) return 'Please choose both the day and the month of your birthday, or neither.';
    if (d.kind === 'partner' && d.pledgeCents === null) return 'Please choose or enter an amount.';
    return '';
  }
  function err(id, text) { var e = $(id); e.textContent = text; e.classList.toggle('on', !!text); }

  function review() {
    var d = payload();
    var p = problem(d);
    err('#form-error', p);
    if (p) return;
    var rows = [['Registering as', d.kind === 'partner' ? 'Partner' : 'Visitor'], ['Name', d.name], ['Phone', d.phone]];
    if (d.birthDay) rows.push(['Birthday', d.birthDay + ' ' + MONTHS[d.birthMonth - 1]]);
    if (d.kind === 'visitor') {
      rows.push(['Welcome SMS', d.welcomeOk ? 'Yes' : 'No'], ['Sunday invitation', d.inviteOk ? 'Yes' : 'No']);
    } else if (d.partnerType === 'monthly') {
      rows.push(['Monthly pledge', money(d.pledgeCents)]);
      rows.push(['Reminder date', d.pledgeDay === 31 ? 'Last day of the month' : ordinal(d.pledgeDay)]);
      rows.push(['Monthly SMS', d.textsOk ? 'Yes' : 'No']);
    } else {
      rows.push(['One-time gift', money(d.pledgeCents)]);
    }
    var dl = $('#summary');
    dl.textContent = '';
    rows.forEach(function (r) {
      var div = document.createElement('div'), dt = document.createElement('dt'), dd = document.createElement('dd');
      dt.textContent = r[0]; dd.textContent = r[1]; div.appendChild(dt); div.appendChild(dd); dl.appendChild(div);
    });
    err('#send-error', '');
    show('review');
  }

  $$('[data-go]').forEach(function (b) {
    b.addEventListener('click', function () {
      var to = b.getAttribute('data-go');
      if (to === 'review') review(); else { if (to === 'form') sync(); show(to); }
    });
  });

  f.addEventListener('submit', function (e) {
    e.preventDefault();
    var btn = $('#submit');
    btn.disabled = true; btn.textContent = 'Sending…';
    var xhr = new XMLHttpRequest();
    xhr.open('POST', '/api/welcome');
    xhr.setRequestHeader('content-type', 'application/json');
    xhr.timeout = 20000;
    function fail(text) { btn.disabled = false; btn.textContent = 'Submit'; err('#send-error', text); }
    xhr.onload = function () {
      var body = {};
      try { body = JSON.parse(xhr.responseText || '{}'); } catch (x) {}
      if (xhr.status === 201) {
        $('#done-title').textContent = 'Thank you, ' + (body.firstName || 'friend') + '!';
        if (body.checkinCode) {
          $('#code-qr').src = '/checkin/' + body.checkinCode + '.svg';
          $('#code-qr').alt = 'Check-in code ' + body.checkinCode;
          $('#code-text').textContent = body.checkinCode;
          $('#code-box').hidden = false;
        }
        show('done');
      } else if (xhr.status === 429) {
        fail('Too many tries from this network. Please wait a little and try again.');
      } else {
        fail(body.error || 'Something went wrong. Please try again.');
      }
    };
    xhr.onerror = xhr.ontimeout = function () { fail("Couldn't send. Check your connection and try again."); };
    xhr.send(JSON.stringify(payload()));
  });
  var team = (/[?&]team=([a-z0-9-]{2,20})(?:&|$)/.exec(location.search) || [])[1];
  if (team) f.team.value = team;
  sync();
})();
</script>
</body>
</html>
`;
