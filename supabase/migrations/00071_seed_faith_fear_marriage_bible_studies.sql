-- Seeds three short Bible Study courses (3/5/7-day) so Plans has real
-- variety in length and topic, not just the two existing long-form
-- courses: "Living by Faith" (3 days), "Overcoming Fear" (5 days), and
-- "Building a Christ-Centered Marriage" (7 days). Published immediately,
-- same as 00052/00064. Verse ranges use a plain hyphen, not an en dash --
-- bible-api.com (ScriptureRemoteDataSource) 404s on an en dash.
do $$
declare
  v_course_id uuid;
begin
  -- ===================== Living by Faith (3 days) =====================
  insert into public.bible_study_courses (title, description, is_published, sort_order)
  values (
    'Living by Faith',
    'A 3-day study on what faith actually is, why it matters to God, and how it shows up in daily obedience.',
    true,
    (select coalesce(max(sort_order), -1) + 1 from public.bible_study_courses)
  )
  returning id into v_course_id;

  insert into public.bible_study_lessons (course_id, title, body, scripture_reference, sort_order) values

  (v_course_id, 'Faith Is Not a Feeling', $c1d1$Key Verse: Hebrews 11:1

"Now faith is the substance of things hoped for, the evidence of things not seen."

Many people wait to feel confident before they trust God. They treat faith like a mood -- something that rises on a good day and disappears on a hard one. But biblical faith was never meant to be a feeling you wait for. It is a decision you make.

Hebrews describes faith as substance and evidence -- something solid, not something emotional. Faith is choosing to stand on what God has said even when your circumstances, your emotions, and your own understanding are pulling you in the opposite direction.

This does not mean feelings are wrong or that you have to pretend everything is fine. It means your feelings do not get the final vote. God's word does.

Romans 10:17 tells us faith comes from hearing, and hearing from the word of God. Faith is built the same way a muscle is built: by use, over time, through exposure to what God has said -- not by waiting for a sudden rush of confidence.

Today, faith may not feel strong. That is not the test. The test is whether you will act on what God has said regardless of how you feel about it.

Supporting Scriptures: Romans 10:17; 2 Corinthians 5:7

Reflection: Have I been waiting to "feel" faith before I act on it? What would it look like to trust God today regardless of how I feel?

Prayer: Father, I confess that I often wait for confidence before I obey. Teach me to trust Your word above my feelings. Build my faith through Your word, not through my moods. Help me take a step of trust today, even if my feelings have not caught up yet. In Jesus' name, Amen.$c1d1$, 'Hebrews 11:1; Romans 10:17; 2 Corinthians 5:7', 0),

  (v_course_id, 'Faith Pleases God', $c1d2$Key Verse: Hebrews 11:6

"But without faith it is impossible to please him: for he that cometh to God must believe that he is, and that he is a rewarder of them that diligently seek him."

This verse has two parts, and most people only hold onto the first one. They believe God exists. Far fewer genuinely believe the second part -- that God rewards those who diligently seek Him.

It is possible to believe in God and still doubt that He is good to you specifically. You can affirm His existence in a church service and still quietly wonder, deep down, whether He actually notices your situation or cares enough to respond.

Hebrews 11:6 will not let faith stop at "God exists." It pushes faith further, to "God rewards those who seek Him." That is a much more personal, much more vulnerable kind of trust.

Jeremiah 29:11-13 says something similar: God has plans to give hope and a future, and when His people seek Him with their whole heart, they find Him. Seeking is not passive. It is diligent -- consistent, intentional, unwilling to give up.

Faith that pleases God is not just believing He is real. It is believing He is for you.

Supporting Scriptures: Psalm 34:8-10; Jeremiah 29:11-13

Reflection: Do I believe God exists but secretly doubt that He rewards those who diligently seek Him? What would change in my prayer life if I fully believed both?

Prayer: Lord, I believe You are real, but help my unbelief where I doubt Your goodness toward me. Teach me to seek You diligently, not half-heartedly. Thank You that You are a rewarder, not a distant observer. I choose today to believe that seeking You is never wasted. In Jesus' name, Amen.$c1d2$, 'Hebrews 11:6; Jeremiah 29:11-13', 1),

  (v_course_id, 'Faith That Acts', $c1d3$Key Verse: James 2:17

"Even so faith, if it hath not works, is dead, being alone."

Faith was never meant to stay in your heart or your head alone. James is direct about this: faith without action is dead. Not weak, not incomplete -- dead.

This is not about earning salvation through good deeds. It is about recognizing that real trust always produces movement. If you genuinely believe God will provide, you stop living in panic. If you genuinely believe God has forgiven you, you stop living in shame. If you genuinely believe God is leading you, you take the next step even without the full picture.

Think about someone who says they trust God for provision but refuses to look for work, submit an application, or try again after being told no. Or someone who says they trust God to restore a relationship but refuses to have the honest conversation that restoration requires. Faith without the matching action is just a nice sentence.

Joshua 1:9 is a command, not a suggestion: be strong and of good courage, because the Lord your God is with you wherever you go. Courage is faith in motion.

You do not need the entire plan before you take a step. You need enough faith for the next one.

Supporting Scriptures: James 2:14-17; Joshua 1:9; Luke 6:46-48

Reflection: What is one step of obedience I have been delaying while waiting for more faith, more clarity, or more confidence?

Prayer: Father, forgive me for the times I have said I trust You while refusing to move. Give me faith that acts, not just faith that talks. Show me the next step, and give me courage to take it today, trusting You with what I cannot yet see. In Jesus' name, Amen.$c1d3$, 'James 2:14-26; Joshua 1:9', 2);

  -- ===================== Overcoming Fear (5 days) =====================
  insert into public.bible_study_courses (title, description, is_published, sort_order)
  values (
    'Overcoming Fear',
    'A 5-day study on facing fear and anxiety with God''s presence, love, power, and peace.',
    true,
    (select coalesce(max(sort_order), -1) + 1 from public.bible_study_courses)
  )
  returning id into v_course_id;

  insert into public.bible_study_lessons (course_id, title, body, scripture_reference, sort_order) values

  (v_course_id, 'You Are Not Alone', $c2d1$Key Verse: Isaiah 41:10

"Fear thou not; for I am with thee: be not dismayed; for I am thy God: I will strengthen thee; yea, I will help thee; yea, I will uphold thee with the right hand of my righteousness."

Fear grows best in isolation. The moment you start believing you are facing something alone, the situation feels bigger and you feel smaller.

God's most repeated command in Scripture is some version of "do not fear," and it is almost always paired with a reason: because I am with you. Not because the danger isn't real. Not because the outcome is guaranteed to look the way you want. Because He is present.

Joshua was told to be strong and courageous as he faced the overwhelming task of leading Israel into the promised land -- not because the enemies were small, but because God promised, "I will not fail thee, nor forsake thee." Moses told the same generation, as they stood before giants in the land, that the Lord their God goes before them; He will never leave them nor forsake them.

Whatever you are facing today, you are not facing it with your own strength, your own wisdom, or your own resources. You are facing it with God's presence attached to you.

Supporting Scriptures: Joshua 1:9; Deuteronomy 31:6

Reflection: What situation makes me feel like I am facing it alone? How does remembering God's presence change the size of that fear?

Prayer: Lord, thank You that I am never truly alone. When fear tells me I am facing this by myself, remind me of Your presence. Strengthen me, help me, and uphold me today, just as You have promised. In Jesus' name, Amen.$c2d1$, 'Isaiah 41:10; Joshua 1:9; Deuteronomy 31:6', 0),

  (v_course_id, 'Perfect Love Casts Out Fear', $c2d2$Key Verse: 1 John 4:18

"There is no fear in love; but perfect love casteth out fear: because fear hath torment. He that feareth is not made perfect in love."

Much of our fear is quietly connected to a question we rarely say out loud: am I truly loved? Fear of rejection, fear of failure, fear of punishment -- all of it tends to trace back to uncertainty about whether we are safe and accepted.

John says perfect love removes that torment. Not love that has to be earned through performance, but love that has already been settled through Christ. Romans 8:15 says we have not received a spirit of bondage again to fear, but the Spirit of adoption -- we are not servants trying to earn approval, we are children who already belong.

Zephaniah 3:17 paints an extraordinary picture: God rejoices over you with singing. Not tolerates. Not merely forgives. Rejoices.

When you are secure in how loved you are, fear loses a lot of its grip, because fear thrives on uncertainty about where you stand.

Supporting Scriptures: Romans 8:15; Zephaniah 3:17

Reflection: Is my fear connected to doubting God's love for me? What would it look like to rest in being loved rather than striving to be accepted?

Prayer: Father, thank You that Your love for me is not based on my performance. Where fear has made me doubt that I am truly loved, replace it with the security of knowing I am Your child. Let Your perfect love drive out every torment today. In Jesus' name, Amen.$c2d2$, '1 John 4:16-18; Romans 8:15; Zephaniah 3:17', 1),

  (v_course_id, 'A Spirit of Power, Not Fear', $c2d3$Key Verse: 2 Timothy 1:7

"For God hath not given us the spirit of fear; but of power, and of love, and of a sound mind."

Paul wrote this to Timothy, a young leader who was apparently intimidated by the weight of his calling. Paul's reminder is blunt: that spirit of fear did not come from God.

This matters because fear can start to feel like your identity -- "I've always been an anxious person," "I just worry about everything." Scripture does not deny that fear is real or that it can feel overwhelming. It simply refuses to let fear be the final word on who you are or what you carry.

Instead, God has given power -- strength to face what intimidates you. Love -- which 1 John 4 already told us drives fear out. And a sound mind -- clarity and self-control instead of spiraling thoughts.

1 Peter 5:8-9 tells us to be sober and vigilant, because an adversary seeks to devour, and to resist him, steadfast in the faith. Fear is sometimes a spiritual pressure to resist, not just an emotion to quietly manage.

You are not required to carry a spirit that was never assigned to you by God.

Supporting Scriptures: Psalm 27:1; 1 Peter 5:8-9

Reflection: Where have I accepted fear as "just who I am" rather than recognizing it as something I can resist in God's strength?

Prayer: Lord, I refuse the spirit of fear that was never Yours to give me. Fill me instead with Your power, Your love, and a sound mind. Help me resist fear today instead of accepting it as my identity. In Jesus' name, Amen.$c2d3$, '2 Timothy 1:7; Psalm 27:1; 1 Peter 5:8-9', 2),

  (v_course_id, 'Do Not Be Anxious', $c2d4$Key Verse: Philippians 4:6-7

"Be careful for nothing; but in every thing by prayer and supplication with thanksgiving let your requests be made known unto God. And the peace of God, which passeth all understanding, shall keep your hearts and minds through Christ Jesus."

Paul does not say "be anxious about nothing" because anxiety is easy to switch off. He gives a replacement action: pray about everything, with thanksgiving, and let God know exactly what you need.

Notice the order. It is not "wait until you feel peaceful, then pray." It is "pray, and the peace will come" -- a peace that does not even make logical sense given the circumstances, because it does not come from the circumstances. It comes from God, guarding your heart and mind.

Jesus made a similar point in Matthew 6: worrying cannot add a single hour to your life. It does not solve tomorrow's problem; it only steals strength from today.

1 Peter 5:7 puts it simply: cast all your care on Him, because He cares for you. Not because He is annoyed by your worry and wants you to stop bothering Him with it -- because He genuinely cares about what concerns you.

Supporting Scriptures: Matthew 6:25-27; 1 Peter 5:7

Reflection: What specific worry have I been carrying instead of handing to God in prayer? Write it down and pray about it by name today, with thanksgiving.

Prayer: Father, I bring my worry to You instead of carrying it alone. Thank You for caring about what concerns me. I ask for Your peace -- the kind that does not depend on my circumstances making sense -- to guard my heart and mind today. In Jesus' name, Amen.$c2d4$, 'Philippians 4:6-7; Matthew 6:25-27; 1 Peter 5:7', 3),

  (v_course_id, 'The Lord Is My Light and Salvation', $c2d5$Key Verse: Psalm 27:1

"The LORD is my light and my salvation; whom shall I fear? the LORD is the strength of my life; of whom shall I be afraid?"

David wrote this surrounded by real enemies, not hypothetical ones. This psalm was not written from a place of safety looking back on fear -- it was written in the middle of genuine danger.

What changes the equation is not the size of the threat. It is the size of God as David saw Him: light in darkness, salvation in danger, strength when his own strength was not enough. When God is correctly seen, the question "whom shall I fear?" stops being rhetorical and starts being a real declaration.

Psalm 56:3 gives us the practical response for the moment fear rises: "What time I am afraid, I will trust in thee." Not "if I ever feel afraid again, something is wrong with my faith" -- fear may still rise, but it does not have to be where you stay.

Romans 8:31 asks the same kind of question from the other direction: if God is for us, who can be against us? Not "nothing bad can happen" -- but nothing can out-power the God who is for you.

As you finish this study, the circumstances that triggered your fear this week may not have changed yet. But the way you see God can change today.

Supporting Scriptures: Psalm 27:1-3; Psalm 56:3; Romans 8:31

Reflection: What "enemy" -- real or emotional -- feels bigger than God in my life right now? Write out Psalm 27:1 as a personal declaration over that situation today.

Prayer: Lord, You are my light and my salvation, the strength of my life. I will not let what I fear grow bigger than who You are. When fear rises, I choose to trust in You. Thank You that You are for me, and nothing can stand against that. In Jesus' name, Amen.$c2d5$, 'Psalm 27:1-3; Psalm 56:3; Romans 8:31', 4);

  -- =========== Building a Christ-Centered Marriage (7 days) ===========
  insert into public.bible_study_courses (title, description, is_published, sort_order)
  values (
    'Building a Christ-Centered Marriage',
    'A 7-day study on God''s design for marriage -- covenant, love, unity, communication, forgiveness, and reflecting Christ together.',
    true,
    (select coalesce(max(sort_order), -1) + 1 from public.bible_study_courses)
  )
  returning id into v_course_id;

  insert into public.bible_study_lessons (course_id, title, body, scripture_reference, sort_order) values

  (v_course_id, 'Marriage Was God''s Idea', $c3d1$Key Verse: Genesis 2:24

"Therefore shall a man leave his father and his mother, and shall cleave unto his wife: and they shall be one flesh."

Marriage is not a human invention that God later approved of. It was God's idea from the very beginning, instituted in the garden before sin ever entered the world. He looked at Adam alone and said it was not good, then designed a solution: a companion, a covenant, a union.

That origin matters. If marriage is just a private social arrangement between two people, it can be renegotiated whenever it becomes inconvenient. But if marriage is a covenant instituted by God, it carries a weight and a purpose beyond the two people in it.

Jesus affirmed this design directly in Matthew 19, quoting Genesis and adding, "what therefore God hath joined together, let not man put asunder." This was not a new rule He invented -- He was pointing back to the original design.

Understanding that your marriage was God's idea changes how you approach it. It is not simply about compatibility or convenience. It is a covenant He designed, which means He also has the wisdom for how to sustain it.

Supporting Scriptures: Genesis 2:18-24; Matthew 19:4-6

Reflection: Do I view my marriage as a sacred covenant with God's fingerprints on it, or just a private arrangement between two people?

Prayer: Father, thank You that marriage was Your idea before it was ours. Help me treat my marriage as the covenant You designed it to be, not just an arrangement I can walk away from when it is difficult. Teach me Your wisdom for this relationship. In Jesus' name, Amen.$c3d1$, 'Genesis 2:18-24; Matthew 19:4-6', 0),

  (v_course_id, 'Love That Serves', $c3d2$Key Verse: Ephesians 5:25

"Husbands, love your wives, even as Christ also loved the church, and gave himself for it."

Ephesians 5 begins with mutual submission -- "submitting yourselves one to another in the fear of God" -- before it gives specific instructions to husbands and wives. This is not a chapter about control. It is a chapter about service.

Husbands are called to love their wives the way Christ loved the church: sacrificially, by giving Himself. That is an extremely high standard. It is not "love her as long as she deserves it" -- it is love modeled after a cross.

Wives are called to respect their husbands, and 1 Corinthians 13 reminds both spouses what love actually looks like in practice: patient, kind, not self-seeking, not easily angered, keeping no record of wrongs.

Real love in marriage is defined by action and sacrifice, not just by feeling. It shows up in small, repeated choices to serve rather than to be served -- the dishes done without being asked, the hard conversation initiated instead of avoided, the apology offered first.

Supporting Scriptures: Ephesians 5:21-33; 1 Corinthians 13:4-7

Reflection: In what practical way can I serve my spouse today the way Christ serves the church?

Prayer: Lord, teach me to love my spouse sacrificially, the way Christ loved the church. Show me the practical, everyday ways I can serve rather than demand to be served. Let my love look like action, not just words. In Jesus' name, Amen.$c3d2$, 'Ephesians 5:21-33; 1 Corinthians 13:4-7', 1),

  (v_course_id, 'Becoming One', $c3d3$Key Verse: Mark 10:8

"And they twain shall be one flesh: so then they are no more twain, but one."

Oneness in marriage is not something that happens automatically on a wedding day. It is a process -- a daily choice to move from "mine" to "ours."

This shows up in practical places: finances treated as "ours" instead of "my money and your money." Decisions made together instead of unilaterally. Friendships and extended family relationships that strengthen the marriage instead of competing with it. Spiritual life pursued together, not in parallel isolation.

Amos 3:3 asks a simple question: can two walk together unless they are agreed? Unity requires ongoing agreement -- not that you never disagree, but that you work toward shared direction rather than separate paths.

Becoming one does not erase your individuality. It means your individuality is now invested in a shared life rather than guarded as separate territory.

Supporting Scriptures: Genesis 2:24; Amos 3:3

Reflection: Where in our marriage am I still operating as "mine" instead of "ours"?

Prayer: Father, help us become one in every area of our marriage -- our finances, our decisions, our priorities, our faith. Remove any part of me that is still guarding "mine" instead of building "ours." Help us walk in agreement with each other and with You. In Jesus' name, Amen.$c3d3$, 'Genesis 2:24; Mark 10:6-9; Amos 3:3', 2),

  (v_course_id, 'Communication That Honors', $c3d4$Key Verse: Ephesians 4:29

"Let no corrupt communication proceed out of your mouth, but that which is good to the use of edifying, that it may minister grace unto the hearers."

Words carry weight in marriage that they do not carry anywhere else, because no one else hears from you as often or as unguarded as your spouse does.

Ephesians 4:29 sets a clear standard: speech that builds up, not speech that tears down. That standard does not pause during an argument -- in fact, that is exactly when it is hardest, and most needed.

James 1:19 gives the practical sequence: swift to hear, slow to speak, slow to wrath. Most conflict escalates because that order gets reversed -- we are quick to speak and slow to actually listen.

Proverbs 15:1 adds another layer: a soft answer turns away wrath, but grievous words stir up anger. The tone you choose in a hard conversation often determines where that conversation ends up.

None of this means avoiding honesty. It means pursuing honesty in a way that honors the other person, even when the conversation is difficult.

Supporting Scriptures: James 1:19-20; Proverbs 15:1

Reflection: How do I typically speak to my spouse when I am frustrated? What would change if I paused before responding?

Prayer: Lord, guard my mouth, especially when I am frustrated or hurt. Help me listen before I speak, and speak in a way that builds up rather than tears down. Let my words minister grace to my spouse, even in disagreement. In Jesus' name, Amen.$c3d4$, 'Ephesians 4:29-32; James 1:19-20; Proverbs 15:1', 3),

  (v_course_id, 'Forgiveness in Marriage', $c3d5$Key Verse: Colossians 3:13

"Forbearing one another, and forgiving one another, if any man have a quarrel against any: even as Christ forgave you, so also do ye."

Every marriage, over time, accumulates offenses -- words said carelessly, promises broken, needs unmet, moments of selfishness. No marriage is exempt from needing forgiveness, because no marriage involves two perfect people.

Colossians 3:13 sets the standard for how we forgive: even as Christ forgave us. That is a forgiveness that was costly, undeserved, and complete -- not a forgiveness that keeps score or waits for the other person to earn it back.

Forgiveness does not mean pretending the offense did not happen or that it did not hurt. It means releasing the right to continue punishing the other person for it. Matthew 18 reminds us this is not a one-time event but a posture -- seventy times seven, as Jesus put it, meaning forgiveness as a way of life, not a limit to be reached.

Unforgiveness quietly poisons a marriage from the inside. It does not stay contained to one issue; it colors every future conversation. Letting go is not weakness -- it is what keeps a marriage able to move forward instead of staying anchored to old wounds.

Supporting Scriptures: Ephesians 4:31-32; Matthew 18:21-22

Reflection: Is there an offense I am still holding against my spouse? What would it take to release it today?

Prayer: Father, thank You for forgiving me completely through Christ. Help me extend that same forgiveness to my spouse, releasing what I have been holding onto. Protect our marriage from bitterness, and help us move forward together, free from old wounds. In Jesus' name, Amen.$c3d5$, 'Colossians 3:12-14; Ephesians 4:31-32; Matthew 18:21-22', 4),

  (v_course_id, 'Guarding Your Marriage', $c3d6$Key Verse: Ecclesiastes 4:12

"And if one prevail against him, two shall withstand him; and a threefold cord is not quickly broken."

A marriage does not drift into strength by accident, and it does not drift into weakness by accident either -- both happen through a series of small, repeated choices over time.

Ecclesiastes 4 describes the strength of partnership, and the image closes with a threefold cord -- not just two strands, but three. In a Christian marriage, the third strand is God Himself, woven through the relationship rather than left on the outside of it.

Guarding a marriage means paying attention to what is pulling at those strands: comparison with other couples, unhealthy friendships that compete for emotional intimacy, screens and work that quietly consume the time a marriage needs, or extended family input that overrides a couple's own decisions.

Proverbs 4:23 instructs us to guard our hearts above everything else, because out of it flow the issues of life -- including the issues that either protect or erode a marriage.

Guarding your marriage is not about building walls against the world. It is about being intentional, together, about what gets access to your heart, your time, and your attention.

Supporting Scriptures: Ecclesiastes 4:9-12; Proverbs 4:23

Reflection: What is one boundary we need to set together to protect our marriage?

Prayer: Lord, be the third strand in our marriage -- woven through every part of it, not left on the outside. Help us guard our hearts and our time from anything that would weaken what You are building between us. Show us, together, what we need to protect. In Jesus' name, Amen.$c3d6$, 'Ecclesiastes 4:9-12; Proverbs 4:23', 5),

  (v_course_id, 'A Marriage That Reflects Christ', $c3d7$Key Verse: Ephesians 5:32

"This is a great mystery: but I speak concerning Christ and the church."

After six days looking at covenant, love, unity, communication, forgiveness, and protection, today lands on the bigger picture: your marriage is meant to be a living picture of something far greater than the two of you.

Paul calls the connection between marriage and Christ's relationship with the church "a great mystery." Your marriage, imperfect as it is, has the potential to show a watching world something true about covenant love, faithfulness, sacrifice, and grace -- or something false about all of those things.

This is not about achieving a flawless marriage. No marriage reflects Christ perfectly, because no two people are perfect. It is about aiming at something beyond your own happiness: a relationship marked by the same grace, patience, and sacrificial love Christ has shown His people.

Revelation 19 describes a future wedding -- Christ and His church -- which every earthly marriage points toward, imperfectly, as a shadow points to the real thing.

As you finish this study, the question is not whether your marriage is perfect. It is whether your marriage, over time, is becoming a clearer reflection of the love God has already shown both of you.

Supporting Scriptures: Ephesians 5:31-33; Revelation 19:7

Reflection: What do people learn about God's love for His people by watching our marriage? Write one declaration of commitment to your spouse, and to God, for this relationship.

Prayer: Father, thank You for the mystery and privilege of marriage. Help our marriage reflect Christ's love for the church more clearly with each passing year -- in our patience, our forgiveness, our sacrifice, and our faithfulness. Build something in us that points others back to You. In Jesus' name, Amen.$c3d7$, 'Ephesians 5:31-33; Revelation 19:7', 6);
end $$;
