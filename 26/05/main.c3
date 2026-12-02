import std::io;
import std::collections;

fn void main()
{
	io::printn(mwbtns("[9] [*9] [/2] [1->9] [oct] [bksp]", 3));
	io::printn(mwbtns("[1->9] [5] [/3] [0->1] [oct] [9] [*7] [bksp] [*9]", 3));
	io::printn(mwbtns_all("[9] [*9] [/2] [1->9] [oct] [bksp]"));
	io::printn(mwbtns_all("[1->9] [5] [/3] [0->1] [oct] [9] [*7] [bksp] [*9]"));
}

fn usz mwbtns(String text, usz n)
{
	List{Op} ops;
	defer ops.free();
	parse_ops(text, &ops);

	@pool()
	{
		HashSet{usz} seen;
		seen.tinit();
		seen.add(0);

		List{usz} front;
		List{usz} next;
		front.tinit();
		next.tinit();
		front.push(0);

		for (usz i = 0; i < n && front.len(); i++)
		{
			foreach (v : front)
			{
				foreach (op : ops)
				{
					usz w = op.doo(v);
					if (seen.add(w)) next.push(w);
				}
			}
			@swap(front, next);
			next.clear();
		}

		usz sum;
		seen.@each(; usz v)
		{
			sum += v;
		};
		return sum;
	};
}

fn usz mwbtns_all(String text)
{
	List{Op} ops;
	defer ops.free();
	parse_ops(text, &ops);

	bool[10000] seen;
	seen[0] = true;

	@pool()
	{
		List{usz} stack;
		stack.tinit();
		stack.push(0);

		while (stack.len())
		{
			usz v = stack.pop()!!;
			foreach (op : ops)
			{
				usz w = op.doo(v);
				if (w < seen.len && !seen[w])
				{
					seen[w] = true;
					stack.push(w);
				}
			}
		}
	};

	usz sum;
	foreach (usz i, s : seen) if (s) sum += i;
	return sum;
}

fn void parse_ops(String text, List{Op}* ops)
{
	char* p = text.ptr;
	char* e = p + text.len;
	while (p < e)
	{
		char* q = p++;
		while (++q < e && *q != ']');ops.push(parse(p, q));
		while (++q < e && *q != '[');p = q;
	}
}

macro usz pq2n(char* p, char* q) => string::to_integer{usz}((String)p[:q - p])!!;

fn Op parse(char* p, char* q)
{
	if (*p == 'b') return mem::new(BkspOp, { .b = 10 });

	if (*p == 'o') return mem::new(OctOp, { .b = 8 });

	if (*p == '*') return mem::new(MulOp, { .n = pq2n(p + 1, q) });

	if (*p == '/') return mem::new(DivOp, { .n = pq2n(p + 1, q) });

	for (char* r = p; r < q; r++) if (*r == '-')
	{
		assert(r - p == 1);
		return mem::new(ReplaceOp, { .l = pq2n(p, r), .r = pq2n(r + 2, q) });
	}

	return mem::new(AppendOp, { .n = pq2n(p, q) });
}

interface Op
{
	fn usz doo(usz v);
}

struct BkspOp (Op)
{
	usz b;
}

struct OctOp (Op)
{
	usz b;
}

struct MulOp (Op)
{
	usz n;
}

struct DivOp (Op)
{
	usz n;
}

struct ReplaceOp (Op)
{
	usz l, r;
}

struct AppendOp (Op)
{
	usz n;
}

fn usz BkspOp.doo(&self, usz v) @dynamic => v / self.b;
fn usz OctOp.doo(&self, usz v) @dynamic
{
	usz r;
	for (usz place = 1; v; v /= self.b, place *= 10) r += (v % self.b) * place;
	return r;
}
fn usz MulOp.doo(&self, usz v) @dynamic => v * self.n;
fn usz DivOp.doo(&self, usz v) @dynamic => v / self.n;

macro usz dpow(usz n)
{
	usz m = 10;
	while (m <= n) m *= 10;
	return m;
}

fn usz ReplaceOp.doo(&self, usz v) @dynamic
{
	usz rp    = dpow(self.r);
	usz place = 1;

	usz res;
	do
	{
		usz d = v % 10;
		if (d == self.l)
		{
			res += self.r * place;
			place *= rp;
		}
		else
		{
			res += d * place;
			place *= 10;
		}
		v /= 10;
	} while (v);
	return res;
}

fn usz AppendOp.doo(&self, usz v) @dynamic
{
	return v * dpow(self.n) + self.n;
}
