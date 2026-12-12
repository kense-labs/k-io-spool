import std;
import io_spool from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for budget in 7 { for threshold in budget + 1 { for prefix in budget + 1 { for n in 7 {
        var s = io_spool::Spool { .. }; assert(io_spool::create(s, threshold, budget));
        let a = "ABCDEF"[0..prefix]; let b = "uvwxyz"[0..n]; assert(io_spool::spill_at(s, a) == prefix);
        let rc = io_spool::spill_at(s, b); let want = prefix + n <= budget;
        var expected = str(""); expected.append(a); if want { expected.append(b); }
        var bytes = str(""); let ok = io_spool::snapshot(s, bytes) && bytes[..] == expected[..] && s.size == expected.len && (s.path.len > 0) == (expected.len > threshold) && s.memory.len <= threshold; let closed = io_spool::close(s);
        law(k, want, rc >= 0, ok && closed); k += 1;
    } } } }
}
