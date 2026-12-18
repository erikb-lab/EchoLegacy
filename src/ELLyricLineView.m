#import "ELLyricLineView.h"

static UIFont *g_lyricFont = nil;
static const CGFloat kLyricLineH = 25.0f;

static UIFont *el_lyric_font(void) {
    if (!g_lyricFont) g_lyricFont = [[UIFont boldSystemFontOfSize:20.0f] retain];
    return g_lyricFont;
}

static double el_word_weight(NSString *w) {
    double wt = (double)[w length] + 2.0;
    unichar last = [w length] > 0 ? [w characterAtIndex:[w length] - 1] : 0;
    if (last == ',' || last == '.' || last == '!' || last == '?' || last == ';') wt += 4.0;
    return wt;
}

/* Greedy word wrap; fills rects (optional) and returns total height. */
static CGFloat el_lyric_layout(NSArray *words, CGFloat width, NSMutableArray *rects) {
    UIFont *font = el_lyric_font();
    CGFloat spaceW = [@" " sizeWithFont:font].width;
    CGFloat x = 0.0f, y = 0.0f;
    for (NSString *w in words) {
        CGFloat ww = [w sizeWithFont:font].width;
        if (x > 0.0f && x + ww > width) {
            x = 0.0f;
            y += kLyricLineH;
        }
        if (rects) [rects addObject:[NSValue valueWithCGRect:CGRectMake(x, y, ww, kLyricLineH)]];
        x += ww + spaceW;
    }
    return y + kLyricLineH;
}

@implementation ELLyricLineView
@synthesize contentHeight = _contentHeight;

+ (NSArray *)wordsInText:(NSString *)text {
    NSMutableArray *out = [NSMutableArray array];
    if (!text) return out;
    for (NSString *p in [text componentsSeparatedByString:@" "]) {
        if ([p length] > 0) [out addObject:p];
    }
    return out;
}

+ (CGFloat)heightForText:(NSString *)text width:(CGFloat)width {
    NSArray *w = [self wordsInText:text];
    if ([w count] == 0) return kLyricLineH;
    return el_lyric_layout(w, width, nil);
}

+ (NSInteger)litWordsForWords:(NSArray *)words elapsed:(double)elapsed duration:(double)duration {
    NSUInteger n = [words count];
    if (n == 0 || duration <= 0.0) return 0;
    /* Singing usually ends a little before the next line starts; long gaps are instrumental breaks. */
    double d = duration * 0.94;
    double cap = (double)n * 0.55 + 1.0;
    if (d > cap) d = cap;
    double total = 0.0;
    for (NSString *w in words) total += el_word_weight(w);
    double acc = 0.0;
    NSInteger lit = 0;
    for (NSUInteger k = 0; k < n; k++) {
        if (elapsed >= (acc / total) * d) lit = (NSInteger)k + 1;
        acc += el_word_weight([words objectAtIndex:k]);
    }
    return lit;
}

- (id)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor clearColor];
        self.opaque = NO;
        self.userInteractionEnabled = NO;
        _wordRects = [[NSMutableArray alloc] init];
    }
    return self;
}

- (void)dealloc {
    [_words release];
    [_wordRects release];
    [super dealloc];
}

- (void)setText:(NSString *)text width:(CGFloat)width {
    [_words release];
    _words = [[ELLyricLineView wordsInText:text] retain];
    [_wordRects removeAllObjects];
    _contentHeight = ([_words count] > 0) ? el_lyric_layout(_words, width, _wordRects) : kLyricLineH;
    _lit = 0;
    _staticBright = NO;
    CGRect f = self.frame;
    f.size.width = width;
    f.size.height = _contentHeight;
    self.frame = f;
    [self setNeedsDisplay];
}

- (void)setLitWords:(NSInteger)count {
    if (count < 0) count = 0;
    if (count == _lit && !_staticBright) return;
    _lit = count;
    _staticBright = NO;
    [self setNeedsDisplay];
}

- (void)setStaticBright:(BOOL)bright {
    if (_staticBright == bright) return;
    _staticBright = bright;
    [self setNeedsDisplay];
}

- (void)drawRect:(CGRect)rect {
    (void)rect;
    UIFont *font = el_lyric_font();
    static UIColor *dim = nil;
    static UIColor *lit = nil;
    static UIColor *plain = nil;
    if (!dim) {
        dim = [[UIColor colorWithWhite:1.0f alpha:0.34f] retain];
        lit = [[UIColor whiteColor] retain];
        plain = [[UIColor colorWithWhite:1.0f alpha:0.86f] retain];
    }
    NSUInteger n = [_words count];
    for (NSUInteger k = 0; k < n && k < [_wordRects count]; k++) {
        CGRect r = [[_wordRects objectAtIndex:k] CGRectValue];
        if (_staticBright) [plain set];
        else if ((NSInteger)k < _lit) [lit set];
        else [dim set];
        [[_words objectAtIndex:k] drawAtPoint:r.origin withFont:font];
    }
}

@end
