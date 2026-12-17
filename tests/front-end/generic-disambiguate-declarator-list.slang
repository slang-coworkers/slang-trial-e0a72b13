//TEST:COMPARE_COMPUTE(filecheck-buffer=CHECK):-cpu -output-using-type
//TEST:COMPARE_COMPUTE(filecheck-buffer=CHECK):-vk -output-using-type

// The initializer of a later declarator in a declaration can use the variables of the earlier
// declarators. The parser looks names up while it parses a function body, to decide whether
// `j <` starts generic arguments or whether `(T)` is a cast, and it must find the earlier
// declarators of the declaration, not a declaration they shadow.

int g<int N>(int x)
{
    return N + x;
}

struct T
{
    int x;
}

int lessThan(int x)
{
    int j = x, k = j < 2;
    return k;
}

int lessThanLater(int x)
{
    int a = x + 7, j = x + 1, k = a + (j < 2);
    return k;
}

int lessThanConditional(int x)
{
    int j = x, k = j < 2 ? 10 : 20;
    return k;
}

int lessThanConst(int x)
{
    const int j = x, k = j < 2;
    return k;
}

int lessThanStaticConst()
{
    static const int j = 1, k = j < 2;
    return k;
}

int shadowsGeneric(int x)
{
    int g = x, k = g < 2;
    return k;
}

int shadowsType(int x)
{
    int T = x, k = (T) - 1;
    return k;
}

int forInit(int x)
{
    int sum = 0;
    for (int i = 0, n = i < x ? 3 : 4; i < n; i++)
        sum += i;
    return sum;
}

// The type that a type specifier declares is visible in every declarator of the declaration,
// and so are the variables declared before.
int typeSpecifierDecl(int x)
{
    struct Pair
    {
        static const int N = 3;
        int v;
    } p = { Pair::N < x }, q = { p.v < 2 };
    return p.v * 10 + q.v;
}

// The member `g` shadows the generic function `g` in the initializer of the member `k`.
struct Constants
{
    static const int g = 1, k = g < 2;
}

int memberInitializer()
{
    return Constants::k;
}

//TEST_INPUT: set outputBuffer = out ubuffer(data=[0 0 0 0 0 0 0 0 0 0 0], stride=4)
RWStructuredBuffer<int> outputBuffer;

[numthreads(1, 1, 1)]
void computeMain()
{
    // CHECK: {{^1$}}
    outputBuffer[0] = lessThan(1);
    // CHECK-NEXT: {{^0$}}
    outputBuffer[1] = lessThan(5);
    // CHECK-NEXT: {{^8$}}
    outputBuffer[2] = lessThanLater(0);
    // CHECK-NEXT: {{^20$}}
    outputBuffer[3] = lessThanConditional(3);
    // CHECK-NEXT: {{^1$}}
    outputBuffer[4] = lessThanConst(0);
    // CHECK-NEXT: {{^1$}}
    outputBuffer[5] = lessThanStaticConst();
    // CHECK-NEXT: {{^1$}}
    outputBuffer[6] = shadowsGeneric(1);
    // CHECK-NEXT: {{^6$}}
    outputBuffer[7] = shadowsType(7);
    // CHECK-NEXT: {{^3$}}
    outputBuffer[8] = forInit(1);
    // CHECK-NEXT: {{^11$}}
    outputBuffer[9] = typeSpecifierDecl(4);
    // CHECK-NEXT: {{^1$}}
    outputBuffer[10] = memberInitializer();
}
