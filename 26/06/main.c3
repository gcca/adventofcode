import std::io;
import std::collections::map;
import std::collections::list;

alias LightMap = HashMap{ulong, List{ulong}};

fn void main(String[] args)
{
	if (args.len < 2)
	{
		io::printn("usage: progn <file>");
		return;
	}

	LightMap map = readLines(args[1]);
	io::printn(middle(&map));

	Point p = locate(&map, { { 47, 30 }, { 29, 59 }, { 56, 35 } }, 2026);
	io::printfn("%d,%d", p[0], p[1]);
}

fn void connect(LightMap* map, ulong a, ulong b)
{
	if (!map.has_key(a))
	{
		List{ulong} l;
		l.init(mem);
		map.set(a, l);
	}
	if (!map.has_key(b))
	{
		List{ulong} l;
		l.init(mem);
		map.set(b, l);
	}
	map.get_ref(a)!!.push(b);
	map.get_ref(b)!!.push(a);
}

fn LightMap readLines(String fname)
{
	char[] flines = file::load_temp(fname)!!;
	LightMap map;
	map.init(mem);
	char* p = flines.ptr;
	char* e = p + flines.len;
	while (p < e)
	{
		char* q = p;
		while (++q < e && *q != '\n');p = parseLine(&map, p, q);
	}
	return map;
}

fn char* parseLine(LightMap* map, char* p, char* e)
{
	char* q = p;
	while (*++q != '-');ulong k = ((String)p[:q - p]).to_ulong()!!;
	while (q < e)
	{
		p = q + 1;
		q = p;
		while (q < e && *q != ',') q++;
		connect(map, k, ((String)p[:q - p]).to_ulong()!!);
	}
	return e + 1;
}

fn ulong middle(LightMap* map)
{
	HashMap{ulong, bool} alive;
	alive.init(mem);
	map.@each(; ulong k, List{ulong} v)
	{
		alive.set(k, true);
	};
	while (alive.len() > 1)
	{
		List{ulong} drop;
		drop.init(mem);
		alive.@each(; ulong k, bool b)
		{
			usz deg = 0;
			foreach (n : map.get(k)!!) if (alive.has_key(n)) deg++;
			if (deg < 4) drop.push(k);
		};
		foreach (k : drop) alive.remove(k);
	}
	ulong r;
	alive.@each(; ulong k, bool b)
	{
		r = k;
	};
	return r;
}

alias Point = long[2];

fn HashMap{ulong, long} bfs(LightMap* map, ulong start)
{
	HashMap{ulong, long} dist;
	dist.init(mem);
	List{ulong} queue;
	queue.init(mem);
	dist.set(start, 0);
	queue.push(start);
	for (sz i = 0; i < queue.len(); i++)
	{
		ulong k = queue[i];
		long d  = dist.get(k)!!;
		foreach (n : map.get(k)!!)
		{
			if (dist.has_key(n)) continue;
			dist.set(n, d + 1);
			queue.push(n);
		}
	}
	return dist;
}

fn HashMap{ulong, Point} layout(LightMap* map)
{
	ulong a;
	map.@each(; ulong k, List{ulong} v)
	{
		if (v.len() == 2) a = k;
	};
	HashMap{ulong, long} da = bfs(map, a);

	long side;
	da.@each(; ulong k, long d)
	{
		if (d > side) side = d;
	};
	side /= 2;

	ulong b;
	map.@each(; ulong k, List{ulong} v)
	{
		if (v.len() == 2 && da.get(k)!! == side) b = k;
	};
	HashMap{ulong, long} db = bfs(map, b);

	HashMap{ulong, Point} pos;
	pos.init(mem);
	da.@each(; ulong k, long d)
	{
		long r = (d + db.get(k)!! - side) / 2;
		pos.set(k, { r, d - r });
	};
	return pos;
}

fn Point transform(long[4] m, Point p, Point off)
{
	return { m[0] * p[0] + m[1] * p[1] + off[0], m[2] * p[0] + m[3] * p[1] + off[1] };
}

fn Point locate(LightMap* map, Point[3] targets, ulong id)
{
	HashMap{ulong, Point} pos = layout(map);

	Point[3] src = { pos.get(1)!!, pos.get(2)!!, pos.get(3)!! };

	long[4][8] ms = {
		{ 1, 0, 0, 1 },
		{ 0, -1, 1, 0 },
		{ -1, 0, 0, -1 },
		{ 0, 1, -1, 0 },
		{ 1, 0, 0, -1 },
		{ -1, 0, 0, 1 },
		{ 0, 1, 1, 0 },
		{ 0, -1, -1, 0 },
	};
	foreach (m : ms)
	{
		Point z   = transform(m, src[0], { 0, 0 });
		Point off = { targets[0][0] - z[0], targets[0][1] - z[1] };
		bool ok   = true;
		for (int i = 1; i < 3; i++)
		{
			Point t = transform(m, src[i], off);
			if (t[0] != targets[i][0] || t[1] != targets[i][1]) ok = false;
		}
		if (ok) return transform(m, pos.get(id)!!, off);
	}
	unreachable("no match");
}
