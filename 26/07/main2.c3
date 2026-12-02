import std::io;
import std::math;
import std::collections;

alias Point = long[2];
alias IndexMap = HashMap{String, sz};
alias Lines = List{Line};

fn void main(String[] args)
{
	if (args.len < 2)
	{
		io::printn("usage: progn <file>");
		return;
	}

	IndexMap ix;
	ix.init(mem);
	Lines lines = readLines(args[1], &ix);

	Point p = solve(&lines, ix.len(), ix.get("X")!!);
	io::printfn("%d,%d", p[0], p[1]);
}

fn Point solve(Lines* lines, sz n, sz target)
{
	sz m       = lines.len();
	sz w       = n + 2;
	double[] a = mem::new_array(double, m * w);
	defer free(a);

	foreach (i, line : lines) line.node.eq(line.n, a[i * w:n], a[i * w + n:2]);

	sz r;
	sz pr = -1;
	for (sz col = 0; col < n && r < m; col++)
	{
		sz best = r;
		for (sz i = r + 1; i < m; i++)
		{
			if (math::abs(a[i * w + col]) > math::abs(a[best * w + col])) best = i;
		}
		if (math::abs(a[best * w + col]) < 1e-9) continue;

		for (sz k = 0; k < w; k++) @swap(a[best * w + k], a[r * w + k]);

		double v = a[r * w + col];
		for (sz k = 0; k < w; k++) a[r * w + k] /= v;

		for (sz i = 0; i < m; i++)
		{
			double f = a[i * w + col];
			if (i == r || f == 0) continue;
			for (sz k = 0; k < w; k++) a[i * w + k] -= f * a[r * w + k];
		}

		if (col == target) pr = r;
		r++;
	}

	double x = a[pr * w + n];
	double y = a[pr * w + n + 1];
	return { (long)math::round(x), (long)math::round(y) };
}

fn Lines readLines(String fname, IndexMap* ix)
{
	char[] flines = file::load_temp(fname)!!;
	Lines lines;
	lines.init(mem);
	char* p = flines.ptr;
	char* e = p + flines.len;
	while (p < e)
	{
		char* q = p;
		while (++q < e && *q != '\n');p = parseLine(&lines, ix, p, q);
	}
	return lines;
}

fn sz word(IndexMap* ix, char* p, char* q)
{
	String s = (String)p[:q - p];
	if (try i = ix.get(s)) return i;
	sz i = ix.len();
	ix.set(s.copy(mem), i);
	return i;
}

macro long pq2n(char* p, char* q)
{
	if (*p == '+') p++;
	return ((String)p[:q - p]).to_long()!!;
}

fn char* parseLine(Lines* lines, IndexMap* ix, char* p, char* e)
{
	char* q = p;
	while (*++q != ' ');sz name = word(ix, p, q);
	p = q + 4;

	if (*p == 'b')
	{
		p += 8;
		q = p;
		while (*++q != ' ');sz a = word(ix, p, q);
		p = q + 5;
		lines.push({ name, mem::new(BetweenNode, { .a = a, .b = word(ix, p, e) }) });
		return e + 1;
	}

	bool at = *p == 'a';
	if (at) p += 3;
	q = p;
	while (*++q != ',');long x = pq2n(p, q);
	p = q + 1;
	q = p;
	while (q < e && *q != ' ') q++;
	long y = pq2n(p, q);

	if (at)
	{
		lines.push({ name, mem::new(AtNode, { .p = { x, y } }) });
	}
	else
	{
		p = q + 6;
		lines.push({ name, mem::new(FromNode, { .d = { x, y }, .ref = word(ix, p, e) }) });
	}
	return e + 1;
}

struct Line
{
	sz n;
	Node node;
}

interface Node
{
	fn void eq(sz n, double[] row, double[] rhs);
}

struct AtNode (Node)
{
	Point p;
}

struct FromNode (Node)
{
	Point d;
	sz ref;
}

struct BetweenNode (Node)
{
	sz a, b;
}

fn void AtNode.eq(&self, sz n, double[] row, double[] rhs) @dynamic
{
	row[n] = 1;
	rhs[0] = self.p[0];
	rhs[1] = self.p[1];
}

fn void FromNode.eq(&self, sz n, double[] row, double[] rhs) @dynamic
{
	row[n] += 1;
	row[self.ref] -= 1;
	rhs[0] = self.d[0];
	rhs[1] = self.d[1];
}

fn void BetweenNode.eq(&self, sz n, double[] row, double[] rhs) @dynamic
{
	row[n] += 2;
	row[self.a] -= 1;
	row[self.b] -= 1;
}
