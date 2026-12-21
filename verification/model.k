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
    var sp = io_spool::Spool { .. };
    assert(io_spool::create(sp, 4, 8));
    assert(io_spool::spill_at(sp, "abcd") == 4);
    var slice = str("");
    let rr = io_spool::read_range(sp, 1, 2, slice);
    let ok1 = !io_spool::is_spilled(sp) && io_spool::remaining(sp) == 4 && rr == 2 && slice[..] == "bc";
    let ok2 = io_spool::seal(sp) && io_spool::spill_at(sp, "e") == -1 && io_spool::remaining(sp) == -1;
    let ok3 = io_spool::reset(sp) && sp.size == 0 && io_spool::remaining(sp) == 8 && io_spool::close(sp);
    law(k, true, ok1 && ok2 && ok3, ok1 && ok2 && ok3); k += 1;
}
