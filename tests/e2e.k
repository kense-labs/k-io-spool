import std;
import io_spool from "..";
import os;
fn main() {
    let text = "K\0abcde";
    for mask in 64 {
        var s = io_spool::Spool { .. }; assert(io_spool::create(s, 3, 7)); var pos = 0;
        for i in text.len {
            if i + 1 < text.len && (mask & (1 << i)) == 0 { continue; }
            assert(io_spool::spill_at(s, "") == 0 && io_spool::spill_at(s, text[pos..i + 1]) == i + 1 - pos);
            assert(s.size == i + 1 && s.memory.len <= 3 && (s.path.len > 0) == (i >= 3)); pos = i + 1;
        }
        assert(io_spool::spool_diagnostic(io_spool::spill_at(s, "X")) == "capacity exceeded");
        var path = str(""); path.append(s.path); assert(stat_size(path, false) == 7);
        var data = str(""); assert(io_spool::snapshot(s, data) && data[..] == text);
        assert(io_spool::close(s) && !file_exists(path) && !io_spool::snapshot(s, data));
    }
    var a = io_spool::Spool { .. }; var b = io_spool::Spool { .. };
    assert(io_spool::create(a, 0, 100000) && io_spool::create(b, 2, 10));
    var large = str(""); large.resize(99999, 42); assert(io_spool::spill_at(a, large) == 99999 && io_spool::spill_at(b, "ok") == 2);
    assert(append_file(a.path, "!") && io_spool::spill_at(a, "x") == -3 && a.sealed);
    var got = str(""); assert(io_spool::snapshot(a, got) && got[..] == large[..] && b.memory[..] == "ok");
    assert(io_spool::is_spilled(a) && !io_spool::is_spilled(b));
    assert(io_spool::remaining(a) == -1 && io_spool::remaining(b) == 8);
    var sub = str(""); assert(io_spool::read_range(b, 1, 1, sub) == 1 && sub[..] == "k");
    var sub_disk = str(""); assert(io_spool::read_range(a, 10, 4, sub_disk) == 4 && sub_disk[..] == large[10..14]);
    assert(io_spool::read_range(b, 2, 1, sub) == -1);
    assert(io_spool::seal(b) && io_spool::spill_at(b, "x") == -1 && io_spool::remaining(b) == -1);
    assert(io_spool::reset(b) && !io_spool::is_spilled(b) && b.size == 0 && io_spool::remaining(b) == 10);
    assert(io_spool::spill_at(b, "hi") == 2);
    assert(io_spool::close(b) && io_spool::close(a)); print("E2E OK");
}
