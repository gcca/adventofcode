import std::io;
import std::collections::map;

fn int main(String[] args)
{
	if (args.len < 2)
	{
		io::printfn("Need file");
		return 1;
	}
	String filename = args[1];

	HashMap{int, int} counts = count_from(filename);
	defer counts.free();

	long largest_topthree  = times_topthree(counts, int::min, fn bool (int x, int y) => x > y);
	long smallest_topthree = times_topthree(counts, int::max, fn bool (int x, int y) => x < y);

	io::printfn("higher_topthree = %d", largest_topthree);
	io::printfn("smallest_topthree = %d", smallest_topthree);

	return 0;
}

fn HashMap{int, int} count_from(String filename)
{
	File f = file::open(filename, "r")!!;
	defer (void)f.close();

	HashMap{int, int} counts;
	counts.init(mem);

	char[1024] buf;
	while (try String line = io::treadline(&f))
	{
		int key    = line.trim().to_int()!!;
		int* count = counts.get_or_create_ref(key);
		*count=+;
	}

	return counts;
}

alias Cmp = fn bool(int, int);

fn long times_topthree(HashMap{int, int} counts, int s, Cmp cmp)
{
	int[3] topks;
	int[3] topcs = { s, s, s };
	counts.@each(; int k, int c)
	{
		for (usz i = 0; i < 3; i++) if (cmp(c, topcs[i]))
		{
			for (usz j = 2; j > i; j--)
			{
				topks[j] = topks[j - 1];
				topcs[j] = topcs[j - 1];
			}
			topks[i] = k;
			topcs[i] = c;
			break;
		}
	};

	long times = 1;
	for (usz i = 0; i < 3; i++) times *= topks[i];

	return times;
}
