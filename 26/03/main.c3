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

	io::printfn("Count = %d", count(forest));
}

fn usz count(String forest)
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

fn void check(String fname, usz expected)
{
	String forest = (String)file::load_temp(fname)!!;
	assert(count(forest) == expected, "%s: wrong square count", fname);
}

fn void test01() @test => check("test01", 1);
fn void test02() @test => check("test02", 1);
fn void test03() @test => check("test03", 1);
fn void test04() @test => check("test04", 1);
fn void test05() @test => check("test05", 2);
fn void test06() @test => check("test06", 2);
fn void test07() @test => check("test07", 2);
fn void test08() @test => check("test08", 2);
fn void test09() @test => check("test09", 5);
fn void test10() @test => check("test10", 30);

fn void test11() @test => check("test11", 1);
fn void test12() @test => check("test12", 1);
fn void test13() @test => check("test13", 1);
fn void test14() @test => check("test14", 1);
fn void test15() @test => check("test15", 6);
fn void test16() @test => check("test16", 6);
fn void test17() @test => check("test17", 5);
fn void test18() @test => check("test18", 196);
