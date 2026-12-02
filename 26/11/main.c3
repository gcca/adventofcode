import std::io;

fn void main(String[] args)
{
	if (args.len < 2)
	{
		io::printn("usage: progn <file>");
		return;
	}

	char[] lines = file::load_temp(args[1])!!;
	io::printfn("result = %d", eval(lines));
}

fn long eval(char[] lines)
{
	char* p = lines.ptr;
	char* e = p + lines.len;

	long acc = 2026;

	while (p < e)
	{
		p += 6;

		char* q = p;
		while (++q < e && *q != ' ');
    
		char op = *(q + 1);

		char* i = q + 3;
		char* j = i;
		while (++j < e && (*j != ' ' && *j != '\n'));
    
		char* f = j;
		if (*j == ' ')
		{
			char cmp = *(j + 8);

			char* m = j + 10;
			char* n = m;
			while (++n < e && *n != '\n');

			long t = *m == 'a' ? acc : ((String)m[:n - m]).to_long()!!;

			bool r = cmp == '<' ? acc >= t : acc <= t;

			if (r)
			{
				p = n + 1;
				continue;
			}
			else
			{
				f = n;
			}
		}

		long l = *p == 'a' ? acc : ((String)p[:q - p]).to_long()!!;
		long r = *i == 'a' ? acc : ((String)i[:j - i]).to_long()!!;

		if (op == '-') r *= -1;

		p = f + 1;
		acc = l + r;
	}

	return acc;
}
