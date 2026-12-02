import std::io;
import std::collections::map;

alias Point = long[2];
alias NodeMap = HashMap{String, Node};
alias PointMap = HashMap{String, Point};

fn void main(String[] args)
{
	if (args.len < 2)
	{
		io::printn("usage: progn <file>");
		return;
	}

	NodeMap nodes = readLines(args[1]);
	PointMap solved;
	solved.init(mem);

	Point p = resolve(&nodes, &solved, "SHOVEL");
	io::printfn("%d,%d", p[0], p[1]);
}

fn Point resolve(NodeMap* nodes, PointMap* solved, String name)
{
	if (try p = solved.get(name)) return p;
	Point p = nodes.get(name)!!.pos(nodes, solved);
	solved.set(name, p);
	return p;
}

fn NodeMap readLines(String fname)
{
	char[] flines = file::load_temp(fname)!!;
	NodeMap nodes;
	nodes.init(mem);
	char* p = flines.ptr;
	char* e = p + flines.len;
	while (p < e)
	{
		char* q = p;
		while (++q < e && *q != '\n');p = parseLine(&nodes, p, q);
	}
	return nodes;
}

macro String word(char* p, char* q) => ((String)p[:q - p]).copy(mem);

macro long pq2n(char* p, char* q)
{
	if (*p == '+') p++;
	return ((String)p[:q - p]).to_long()!!;
}

fn char* parseLine(NodeMap* nodes, char* p, char* e)
{
	char* q = p;
	while (*++q != ' ');String name = word(p, q);
	p = q + 4;

	if (*p == 'b')
	{
		p += 8;
		q = p;
		while (*++q != ' ');String a = word(p, q);
		p = q + 5;
		nodes.set(name, mem::new(BetweenNode, { .a = a, .b = word(p, e) }));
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
		nodes.set(name, mem::new(AtNode, { .p = { x, y } }));
	}
	else
	{
		p = q + 6;
		nodes.set(name, mem::new(FromNode, { .d = { x, y }, .ref = word(p, e) }));
	}
	return e + 1;
}

interface Node
{
	fn Point pos(NodeMap* nodes, PointMap* solved);
}

struct AtNode (Node)
{
	Point p;
}

struct FromNode (Node)
{
	Point d;
	String ref;
}

struct BetweenNode (Node)
{
	String a, b;
}

fn Point AtNode.pos(&self, NodeMap* nodes, PointMap* solved) @dynamic => self.p;

fn Point FromNode.pos(&self, NodeMap* nodes, PointMap* solved) @dynamic
{
	Point r = resolve(nodes, solved, self.ref);
	return { r[0] + self.d[0], r[1] + self.d[1] };
}

fn Point BetweenNode.pos(&self, NodeMap* nodes, PointMap* solved) @dynamic
{
	Point a = resolve(nodes, solved, self.a);
	Point b = resolve(nodes, solved, self.b);
	return { (a[0] + b[0]) / 2, (a[1] + b[1]) / 2 };
}
