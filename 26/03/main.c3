import std::io;

fn void main(String[] args)
{
	if (args.len < 2)
	{
		io::printfn("Need file name");
		return;
	}

	String? forest = (String)file::load_temp(args[1]);
	if (catch err = forest)
	{
		io::printfn("Error reading %s: %s", args[1], err);
		return;
	}
	io::printn(forest);

	io::printfn("Count 1 = %d", count1(forest));
	io::printfn("Count 2 = %d", count2(forest));
}

fn usz count1(String forest)
{
	usz w;
	while (w < forest.len && forest[w] != '\n') w++;

	usz a = 0;
	for (usz i = 0; i < forest.len - w; i++)
	{
		if (forest[i] != '#') continue;
		for (usz j = i + 1; j <= i + w - i % (w + 1); j++)
		{
			if (forest[j] != '#') continue;
			usz s = j - i;
			usz k = i + (w + 1) * s;
			if (k >= forest.len || forest[k] != '#') continue;
			usz l = k + s;
			if (l >= forest.len || forest[l] != '#') continue;
			a++;
		}
	}
	return a;
}

fn usz count2(String forest)
{
	int w;
	while (w < forest.len && forest[w] != '\n') w++;
	int h = (int)forest.len / (w + 1);

	usz a = 0;
	for (int y = 0; y < h; y++)
	{
		for (int x = 0; x < w; x++)
		{
			if (forest[y * (w + 1) + x] != '#') continue;
			for (int dx = 1; x + dx < w; dx++)
			{
				for (int dy = 0; y + dy < h; dy++)
				{
					int x4 = x + dx;
					int y4 = y + dy;
					if (forest[y4 * (w + 1) + x4] != '#') continue;
					int x2 = x4 - dy;
					int y2 = y4 + dx;
					int x3 = x - dy;
					int y3 = y + dx;
					if (y2 >= h || x2 < 0 || x3 < 0 || y3 >= h) continue;
					if (forest[y2 * (w + 1) + x2] != '#') continue;
					if (forest[y3 * (w + 1) + x3] != '#') continue;
					a++;
				}
			}
		}
	}

	return a;
}

fn void check1(String fname, usz expected)
{
	String forest = (String)file::load_temp(fname)!!;
	assert(count1(forest) == expected, "%s: wrong square count1", fname);
}

fn void check2(String fname, usz expected)
{
	String forest = (String)file::load_temp(fname)!!;
	assert(count2(forest) == expected, "%s: wrong square count2", fname);
}

fn void test01() @test => check1("test01", 1);
fn void test02() @test => check1("test02", 1);
fn void test03() @test => check1("test03", 1);
fn void test04() @test => check1("test04", 1);
fn void test05() @test => check1("test05", 2);
fn void test06() @test => check1("test06", 2);
fn void test07() @test => check1("test07", 2);
fn void test08() @test => check1("test08", 2);
fn void test09() @test => check1("test09", 5);
fn void test10() @test => check1("test10", 30);
fn void test11() @test => check2("test11", 1);
fn void test12() @test => check2("test12", 1);
fn void test13() @test => check2("test13", 1);
fn void test14() @test => check2("test14", 1);
fn void test15() @test => check2("test15", 6);
fn void test16() @test => check2("test16", 6);
fn void test17() @test => check2("test17", 5);
fn void test18() @test => check2("test18", 196);
