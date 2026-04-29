CFLAGS = -std=c11 -O2 -w
SRCS = lambda.c vars.c parse.c getbit.c needbit.c error.c print.c debug.c dump.c fgetwc.c fputwc.c

.PHONY: all clean test

all: lambda

lambda: $(SRCS) blc.h
	$(CC) $(CFLAGS) -o $@ $(SRCS)

# Regression test for the fix: empty-continuation at non-exit ABS used to
# trigger "CONTINUATIONS EXHAUSTED" with exit code = some span operand. After
# the fix, it exits 0 and matches Tromp's `uni -b` byte-for-byte.
test: lambda
	@echo "[1] identity bit mode"
	@out=$$(printf '00100101' | ./lambda); test "$$out" = "0101" && echo "  ok ($$out)" || (echo "  FAIL: got $$out"; exit 1)
	@echo "[2] identity byte mode"
	@out=$$(printf '\x20A' | ./lambda -b); test "$$out" = "A" && echo "  ok ($$out)" || (echo "  FAIL: got $$out"; exit 1)
	@echo "[3] reverse.Blc byte mode"
	@out=$$( (cat reverse.Blc; printf 'abcdefgh') | ./lambda -b); test "$$out" = "hgfedcba" && echo "  ok ($$out)" || (echo "  FAIL: got $$out"; exit 1)
	@echo "[4] take1k.blc bit mode (the regression)"
	@if [ -f /tmp/AIT/bin/take1k.blc ] && [ -x /tmp/AIT/uni ]; then \
		(cat /tmp/AIT/bin/take1k.blc; printf 'hello world!') | ./lambda 2>/dev/null > /tmp/lambda.out; \
		(cat /tmp/AIT/bin/take1k.blc; printf 'hello world!') | /tmp/AIT/uni -b 2>/dev/null > /tmp/uni.out; \
		cmp /tmp/lambda.out /tmp/uni.out && echo "  ok (byte-identical to uni)" || (echo "  FAIL: differs from uni"; exit 1); \
	else \
		echo "  skipped (need /tmp/AIT/uni and take1k.blc)"; \
	fi

clean:
	rm -f lambda
