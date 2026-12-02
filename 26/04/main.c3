import std::io;

fn void main(String[] args)
{
	if (args.len != 2)
	{
		io::printn("usage: progn <filename>");
		return;
	}

	String barcodes = (String)file::load_temp(args[1])!!;

	usz t = 0;

	char* c = barcodes.ptr;
	char* e = c + barcodes.len;

	while (c < e)
	{
		char* p = c + 1;
		while (*p != '\n') p++;
		t += lineBar(c[:(usz)(p - c)]);
		c = p + 1;
	}

	io::printfn("total = %d", t);
	io::printfn("oneline = %d", lineBar(oneline(barcodes)));
}

fn usz lineBar(char[] line)
{
	for (usz i = 1; i < line.len; i++)
	{
		if (valid(line, i)) return i;
	}
	return line.len;
}

fn bool valid(char[] line, usz n)
{
	for (usz i = 0; i < n; i++)
	{
		usz a = line[i] != '?' ? line[i] : 0;
		for (usz j = i + n; j < line.len; j += n)
		{
			if (line[j] == '?') continue;
			if ((a + line[j]) % line[j]) return false;
			a = line[j];
		}
	}
	return true;
}

fn char[] oneline(char[] s)
{
	char[] b = mem::new_array(char, s.len);

	usz i = 0;
	foreach (c : s)
	{
		if (c != '\n') b[i++] = c;
	}

	return b[:i];
}
