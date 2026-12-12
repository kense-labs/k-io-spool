namespace io_spool;
import std;
import os;
root struct Spool {
    memory: u8[>..] = [], path: u8[>..] = [], threshold: i64 = 0, limit: i64 = 0, size: i64 = 0, open: bool = false, sealed: bool = false,
}
fn spool_diagnostic(rc: i64) -> const u8[:] {
    if rc == -1 { return "invalid state"; } if rc == -2 { return "capacity exceeded"; } if rc == -3 { return "storage error"; } return "ok";
}
fn create(s: Spool&, threshold: i64, limit: i64) -> bool {
    if s.open || threshold < 0 || threshold > 1048576 || limit < threshold || limit > 1073741824 { return false; }
    s.threshold = threshold; s.limit = limit; s.open = true; s.sealed = false; return true;
}
fn temp_name(out: u8[>..]&) -> bool {
    var bytes: u8[16] = [0; 16]; if !random_bytes(bytes[..]) || !temp_dir(out) { return false; }
    out.append("/kspool-"); for c in bytes { out.push("0123456789abcdef"[c / 16]); out.push("0123456789abcdef"[c % 16]); }
    return stat_size(out, false) < 0;
}
fn spill_at(s: Spool&, data: const u8[:]) -> i64 {
    if !s.open || s.sealed { return -1; }
    if data.len > s.limit - s.size { return -2; }
    if data.len == 0 { return 0; }
    if s.size + data.len <= s.threshold { s.memory.append(data); }
    else if s.path.len == 0 {
        var path = str(""); if !temp_name(path) || !write_file_atomic(path, s.memory) { return -3; }
        if !append_file(path, data) {
            if !delete_file(path) { s.path.append(path); s.sealed = true; }
            return -3;
        }
        s.path.append(path); s.memory.resize(0);
    } else {
        if stat_size(s.path, false) != s.size || !append_file(s.path, data) { s.sealed = true; return -3; }
    }
    s.size += data.len; return data.len;
}
fn snapshot(s: const Spool&, out: u8[>..]&) -> bool {
    if !s.open { return false; }
    if s.path.len == 0 { out.append(s.memory); return true; }
    let id = os_reader::open(s.path); if id == 0 { return false; } defer os_reader::close(id);
    let mark = out.len;
    while out.len - mark < s.size { if os_reader::read(id, out, min(65536, s.size - (out.len - mark))) <= 0 { out.resize(mark); return false; } }
    return true;
}
fn close(s: Spool&) -> bool {
    if s.path.len > 0 && !delete_file(s.path) { return false; }
    s.memory.resize(0); s.path.resize(0); s.size = 0; s.open = false; s.sealed = false; return true;
}
