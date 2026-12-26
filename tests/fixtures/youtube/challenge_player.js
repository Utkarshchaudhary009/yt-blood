function sig(a) {
  var b = a.split("");
  b.reverse();
  b.splice(0, 2);
  b.push("X");
  b.unshift("Z");
  return b.join("");
}

function n(a) {
  var b = a.split("-");
  b.reverse();
  var c = b.join(":");
  var d = c.slice(1);
  var e = d.substring(0, 2);
  var code = String.fromCharCode(65, 66);
  var out = e + "-" + code + ":" + c.charAt(0);
  return decodeURIComponent(encodeURIComponent(out));
}
