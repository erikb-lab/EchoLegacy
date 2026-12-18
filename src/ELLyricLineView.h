#import <UIKit/UIKit.h>

/* One wrapped lyric line drawn word by word: dim words turn white as they are "sung" (karaoke style).
   Pure UIKit text drawing, redrawn only when the lit-word count changes (no offscreen passes). */
@interface ELLyricLineView : UIView {
    NSArray *_words;
    NSMutableArray *_wordRects;
    CGFloat _contentHeight;
    NSInteger _lit;
    BOOL _staticBright;
}
@property (nonatomic, readonly) CGFloat contentHeight;

+ (NSArray *)wordsInText:(NSString *)text;
+ (CGFloat)heightForText:(NSString *)text width:(CGFloat)width;
/* Estimates how many words have been sung `elapsed` seconds into a line lasting `duration` seconds. */
+ (NSInteger)litWordsForWords:(NSArray *)words elapsed:(double)elapsed duration:(double)duration;

- (void)setText:(NSString *)text width:(CGFloat)width;
- (void)setLitWords:(NSInteger)count;
- (void)setStaticBright:(BOOL)bright;
@end
