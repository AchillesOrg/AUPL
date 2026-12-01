# AUPL
Achilles Universal Programming Language

Experimental stage zero: ASCII binary notation for native executable bytes. This is a bootstrap encoding, not yet a general-purpose high-level language. The seed decoder is expressed in the same notation it accepts. CI attempts a byte-for-byte bootstrap test on Linux x86-64. No claim of passing CI until verified.

```sh
sh bootstrap/seed.sh
./auplc < bootstrap/compiler.aupl > stage2
cmp auplc stage2
```
