import std::io;
import std::math;

fn void main(String[] args)
{
	if (args.len < 2)
	{
		io::printn("Usage: progn <file>");
		return;
	}

	char[] content = file::load_temp(args[1])!!;
	io::printn((String)content);

	Sit sit = parseSit(content);
	io::printfn("seed = %s\npstart = %d\nplen = %d", (String)sit.seed, sit.pstart, sit.plen);

	String passw = findPassw(sit);
	io::printn(passw);

	Sit sit100T = parseSit100T(content);
	io::printfn("pstart = %d", sit100T.pstart);
	io::printn(findPassw(sit100T));
}

fn String findPassw(Sit sit)
{
	char[] cs = mem::talloc_array(char, sit.plen);
	for (usz i = 0; i < sit.plen; i++) cs[i] = cChr(sit.pstart + i - 1, sit.seed);
	return (String)cs;
}

fn char cChr(usz i, char[] seed)
{
	while (i >= seed.len)
	{
		usz j = i - seed.len;
		usz g = group(j);
		usz o = offset(g, j);
		i = 2 * (g - 1) - o;
	}
	return seed[i];
}

macro usz group(usz i)
{
	return (usz)math::ceil((math::sqrt((double)(8 * i + 9)) - 1) / 2);
}

macro usz offset(usz g, usz i)
{
	return i - g * (g - 1) / 2;
}

struct Sit
{
	char[] seed;
	ulong pstart;
	uint plen;
}

fn Sit parseSit(char[] content)
{
	char* s = content.ptr;
	char* e = s + content.len;

	Sit sit;

	s += 6;
	char* p = s;
	while (*++p != '\n');sit.seed = s[:p - s];

	p += 17;
	s = p;
	while (*++p != '\n');sit.pstart = ((String)s[:p - s]).to_ulong()!!;

	p += 18;
	s = p;
	while (*++p != '\n' && p < e);sit.plen = ((String)s[:p - s]).to_uint()!!;

	return sit;
}

fn Sit parseSit100T(char[] content)
{
	Sit sit = parseSit(content);
	sit.pstart += 100000000000000;
	return sit;
}
