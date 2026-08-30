-- Seeds the "Growing in Faith, Character, Purpose & Relationship with
-- God" 14-day Bible Study course, provided directly by the client.
-- Published immediately per their request ("so it can just show on the
-- app"). Verse ranges use a plain hyphen rather than the en dash the
-- source text used -- bible-api.com (ScriptureRemoteDataSource) 404s on
-- an en dash, confirmed live, so this is required for the Scripture
-- step to actually resolve each reference.
do $$
declare
  v_course_id uuid;
begin
  insert into public.bible_study_courses (title, description, is_published, sort_order)
  values (
    'Growing in Faith, Character, Purpose & Relationship with God',
    'A 14-day devotional journey through faith, identity, trust, purpose, character, forgiveness, and surrender.',
    true,
    (select coalesce(max(sort_order), -1) + 1 from public.bible_study_courses)
  )
  returning id into v_course_id;

  insert into public.bible_study_lessons (course_id, title, body, scripture_reference, sort_order) values

  (v_course_id, 'Putting God First', $day1$Key Verse: Matthew 6:33

Life has a way of demanding our attention from the moment we wake up. There are bills to pay, responsibilities at work, family matters, relationships, goals, unfinished projects, and questions about the future. Before long, we can spend an entire day solving problems without spending meaningful time with the One who gave us the day.

Jesus addressed this in Matthew 6. He spoke to people who were worried about ordinary things: food, clothing, tomorrow, and whether their needs would be met. Interestingly, Jesus did not tell them that those needs were unimportant. Instead, He redirected their priorities:

"But seek first his kingdom and his righteousness..." — Matthew 6:33

The issue was not that they had responsibilities. The issue was what occupied first place in their hearts.

Jesus pointed toward the birds. They do not plant crops or build barns, yet God feeds them. He pointed toward the flowers, which do not manufacture their own beauty, yet God clothes them beautifully. His message was simple: if God cares for His creation, you can trust Him to care for you.

This does not mean we stop working, planning, budgeting, or taking responsibility. Proverbs 16:3 says, "Commit to the Lord whatever you do, and he will establish your plans." God is not against planning; He wants to be included in it.

Proverbs 3:5–6 takes this even further. We are told to trust God rather than leaning entirely on our own understanding.

Sometimes your understanding will tell you, "This is the only way." God may say, "Wait." Your circumstances may say, "Nothing is happening." God may be working where you cannot see.

Putting God first means saying, "Lord, before I decide what I want from this day, what do You want from me?"

The challenge today is not simply finding more time for God. It is giving Him first place in the time you already have.

Supporting Scriptures: Psalm 37:5; Proverbs 16:3; Colossians 3:17; Psalm 143:8

Reflection: What has been occupying first place in my thoughts lately? What decision, responsibility, or worry do I need to surrender to God?

Prayer: Father, I acknowledge that I sometimes become so focused on responsibilities and problems that I try to carry everything myself. Teach me to seek You first. Direct my decisions and priorities. Help me trust You when I cannot understand what You are doing. Let my plans come under Your authority and give me the wisdom to recognize Your direction. In Jesus' name, Amen.$day1$, 'Matthew 6:25-34; Proverbs 3:5-6', 0),

  (v_course_id, 'Knowing Who You Are in Christ', $day2$Key Verse: 2 Corinthians 5:17

People naturally build identity around things they can see.

A person may say, "I am successful because of my career." Another may define himself through money, relationships, reputation, achievements, mistakes, or what people think about him.

The danger is that all these things can change. Jobs disappear. Businesses fail. Relationships change. People misunderstand you. Money comes and goes. Even your own confidence can change from one season to another.

That is why Scripture gives believers an identity that is deeper than circumstances.

Paul writes: "If anyone is in Christ, the new creation has come: The old has gone, the new is here!" — 2 Corinthians 5:17

Notice that Christianity is not simply God improving an old version of you. Scripture describes something much deeper: new creation.

Think about Paul himself. Before following Jesus, Paul persecuted Christians. He approved of Stephen's death and actively searched for believers to imprison. If anyone could have spent the rest of his life trapped by his past, it was Paul.

But Jesus met him on the road to Damascus in Acts 9. The persecutor eventually became a preacher. The man who tried to destroy the church became one of its greatest missionaries.

God did not pretend Paul's past never happened. Instead, He demonstrated that Paul's past did not have the authority to determine his future.

Ephesians 2:10 says: "For we are God's handiwork, created in Christ Jesus to do good works..."

You are not an accident wandering through life hoping to discover value. God calls you His workmanship. That means your mistakes may explain parts of your story, but they do not have to define your identity.

Romans 8:1 reminds us, "There is now no condemnation for those who are in Christ Jesus." Conviction says, "This needs to change." Condemnation says, "You will never change." God corrects His children, but He does not require them to live permanently chained to yesterday.

Your question therefore becomes less about "Who have I been?" and more about "Who is Christ forming me to become?"

Supporting Scriptures: Romans 8:1; Galatians 2:20; Colossians 3:1–4; 1 Peter 2:9; Acts 9:1–22

Reflection: What negative identity have I carried because of my past? Do I see myself primarily through my failures or through what God says about me?

Prayer: Father, teach me to understand my identity through Christ. Remove the labels I have placed on myself and those I have accepted from others. Help me learn from my past without becoming imprisoned by it. Shape my character and help me live like the person You are calling me to become. Amen.$day2$, '2 Corinthians 5:17; Ephesians 2:8-10', 1),

  (v_course_id, 'Trusting God When You Cannot See', $day3$Key Verse: Hebrews 11:1

One of the hardest parts of faith is the space between God's promise and its fulfillment.

Abraham understood that space. God told Abraham that he would become the father of a great nation. Yet Abraham and Sarah were growing older, and they still had no child.

Imagine waking up year after year remembering what God promised while your circumstances appeared to contradict it. At one point, Abraham was approximately one hundred years old. From a human perspective, the situation looked impossible.

Yet Romans 4:20–21 says Abraham grew strong in faith because he was "fully persuaded that God had power to do what he had promised." That is faith.

Faith does not mean pretending circumstances do not exist. Abraham knew exactly how impossible his circumstances looked. Faith means believing that God is greater than the circumstances you can see.

Hebrews 11:1 describes faith as confidence in what we hope for and assurance about what we do not see.

Sometimes you will pray and receive an immediate answer. Other times you will pray and hear nothing. Days become weeks. Weeks become months. And you begin wondering, "God, did You hear me?"

Psalm 37:7 says: "Be still before the Lord and wait patiently for him."

Waiting is not inactivity. While waiting, Abraham still had to live. Likewise, while you wait on God, continue becoming the person God has called you to be. Continue working. Continue praying. Continue obeying. Continue developing yourself.

Isaiah 55:8–9 reminds us that God's thoughts and ways are higher than ours. You are looking at one chapter. God sees the entire story. Sometimes what feels like God's delay may actually be God's preparation.

Supporting Scriptures: Romans 4:18–21; Isaiah 55:8–9; Psalm 27:13–14; Genesis 12:1–4; Genesis 21:1–7

Reflection: Where am I struggling because God's timing does not match mine? Have I interpreted waiting as abandonment?

Prayer: Father, strengthen my faith while I wait. When circumstances contradict what I have prayed for, remind me that You see what I cannot see. Give me patience without passivity and faith without foolishness. Teach me to remain obedient while trusting Your timing. Amen.$day3$, 'Hebrews 11:1-6; Psalm 37:3-7', 2),

  (v_course_id, 'Letting Go of the Past', $day4$Key Verse: Philippians 3:13–14

Imagine trying to drive forward while staring continuously into the rear-view mirror. The mirror has a purpose. It helps you understand what is behind you. But if you never look forward, eventually you will crash.

The past works similarly. It can teach you. It can humble you. It can remind you how far God has brought you. But it was never designed to become the place where you permanently live.

Peter learned this painfully. On the night Jesus was arrested, Peter insisted that even if everyone abandoned Jesus, he would remain faithful. Hours later, Peter denied knowing Jesus three times. Then the rooster crowed.

Luke 22:61 says Jesus turned and looked directly at Peter. Peter remembered Jesus' words and went outside and wept bitterly. Imagine the guilt. Peter had failed Jesus at one of the most important moments of his life.

But John 21 records something beautiful. After the resurrection, Jesus meets Peter again. Jesus does not destroy him. He restores him. Three times Jesus asks Peter whether he loves Him, and then Jesus gives Peter responsibility: "Feed my sheep."

Peter's greatest failure did not become the final chapter of his life. Later, the same Peter stood boldly in Acts 2 and preached Christ publicly. Thousands responded.

Isaiah 43:18–19 says: "Forget the former things; do not dwell on the past. See, I am doing a new thing!"

You cannot change yesterday. But through God's grace, yesterday can change you. Repent where repentance is necessary. Apologize where an apology is necessary. Learn what must be learned. Then continue walking.

Supporting Scriptures: Luke 22:54–62; John 21:15–19; Acts 2:14–41; Psalm 51:10–12; Romans 8:1

Reflection: What failure, regret, disappointment, or hurt am I repeatedly replaying? What would moving forward actually require from me?

Prayer: Jesus, I give You the parts of my past that I cannot change. Forgive me where I have sinned. Heal me where I have been wounded. Give me courage to make right what I can and wisdom to release what I cannot. Do not allow yesterday to prevent me from walking into what You have prepared ahead. Amen.$day4$, 'Philippians 3:12-14; Isaiah 43:18-19', 3),

  (v_course_id, 'Strength in Difficult Seasons', $day5$Key Verse: Isaiah 40:31

There are seasons when strength does not look like winning. Sometimes strength simply looks like continuing.

Elijah experienced something remarkable in 1 Kings 18. He confronted the prophets of Baal on Mount Carmel and witnessed God answer with fire. It was a massive spiritual victory. Yet one chapter later, Elijah was exhausted, afraid, and sitting under a tree asking God to take his life. The same man. Different day.

That story reminds us that even strong people become tired. God's response is interesting. He does not immediately lecture Elijah. Elijah sleeps. An angel gives him food. He rests again. Then God begins dealing with his heart.

Sometimes we become frustrated with ourselves because we expect to remain strong every moment. But Scripture repeatedly shows human weakness meeting God's strength.

Isaiah 40:29 says: "He gives strength to the weary and increases the power of the weak." God never promised that you would never become tired. He promised that your weakness would not exhaust His strength.

Paul discovered this when he begged God to remove what he called a thorn in his flesh. God's response was: "My grace is sufficient for you, for my power is made perfect in weakness." — 2 Corinthians 12:9

Some battles God removes. Others He gives you strength to walk through. The question is not always, "God, how quickly can You get me out?" Sometimes the better prayer is: "God, who are You forming me into while I walk through this?"

Supporting Scriptures: 1 Kings 19:1–18; 2 Corinthians 12:8–10; Psalm 46:1–3; Psalm 34:17–18

Reflection: Where am I currently tired? Am I relying entirely on my own strength?

Prayer: Father, You know where I am tired even when other people cannot see it. Renew my strength. Give me wisdom to rest when necessary and courage to continue when necessary. Use this season to develop endurance, humility, faith, and character within me. Amen.$day5$, 'Isaiah 40:28-31; James 1:2-4', 4),

  (v_course_id, 'Winning the Battle in Your Mind', $day6$Key Verse: Romans 12:2

Before many battles become actions, they begin as thoughts. Fear starts with a thought. Temptation often starts with a thought. Bitterness grows through repeated thoughts. Comparison grows when we repeatedly focus on someone else's life.

This is why Scripture places such importance on the mind. Paul says: "Be transformed by the renewing of your mind." — Romans 12:2

Notice the sequence. Renewed thinking produces transformed living.

David gives us an interesting example in 1 Samuel 30. He returned to Ziklag and discovered that the city had been burned and their families taken captive. His own men became so overwhelmed that they discussed stoning him. David had every reason to collapse emotionally. Yet Scripture says: "David strengthened himself in the Lord his God." He deliberately redirected himself toward God.

Philippians 4:8 gives us a practical filter for our thoughts: think about what is true, noble, right, pure, lovely, admirable, excellent, and praiseworthy. That means every thought does not deserve permanent residence in your mind. A thought can enter without being invited. You decide whether you feed it.

Second Corinthians 10:5 tells believers to "take captive every thought to make it obedient to Christ."

Ask yourself: Is this thought true? Is this fear based on reality or imagination? Does this thought agree with Scripture? Is repeatedly thinking about this helping me become more like Christ?

You cannot always control which thoughts knock on the door. But you can become disciplined about which thoughts you allow to move in.

Supporting Scriptures: 1 Samuel 30:1–8; 2 Corinthians 10:3–5; Isaiah 26:3; Colossians 3:2; Psalm 139:23–24

Reflection: Which thought pattern has been dominating my mind lately? What truth from Scripture contradicts it?

Prayer: Father, renew my mind. Expose thoughts rooted in fear, pride, jealousy, anger, lust, bitterness, or insecurity. Teach me to recognize lies quickly and replace them with truth. Guard my heart and mind through Christ Jesus. Amen.$day6$, 'Romans 12:1-2; Philippians 4:6-9', 5),

  (v_course_id, 'Walking in God''s Purpose', $day7$Key Verse: Romans 8:28

Joseph probably did not imagine God's purpose would involve a pit. As a young man, Joseph dreamed that God would elevate him. Then his brothers betrayed him. He was sold into slavery. Later, after serving faithfully in Potiphar's house, he was falsely accused and imprisoned.

Imagine Joseph asking: "God, how does any of this connect with what You showed me?"

Eventually Joseph was brought before Pharaoh because God had given him the ability to interpret dreams. He became second-in-command over Egypt. Then famine came. The position God gave Joseph allowed him to save countless lives—including the family that had betrayed him.

Years later Joseph told his brothers: "You intended to harm me, but God intended it for good..." — Genesis 50:20

Romans 8:28 carries the same principle. It does not say everything that happens is good. Betrayal was not good. False accusation was not good. Prison was not good. But God remained capable of working through all of it.

Sometimes purpose becomes visible only when you look backwards. Things that appeared disconnected begin making sense. Skills you learned. People you met. Doors that closed. Difficult seasons you survived. God can weave pieces together that you could never have connected yourself.

Purpose therefore requires trust. Your responsibility is not to understand every chapter before living it. Your responsibility is to remain faithful in the chapter you are currently in.

Supporting Scriptures: Genesis 37; Genesis 39–41; Genesis 50:19–21; Ephesians 2:10; Proverbs 19:21

Reflection: Am I being faithful with what God has placed in front of me now, or am I constantly waiting for something bigger?

Prayer: Father, align my life with Your purposes. Use my abilities, experiences, opportunities, disappointments, and even difficult seasons for Your glory. Give me faithfulness in small things and humility when greater opportunities arrive. Amen.$day7$, 'Jeremiah 29:11-13; Romans 8:28', 6),

  (v_course_id, 'Discipline and Self-Control', $day8$Key Verse: Galatians 5:22–23

Samson was incredibly strong physically but dangerously undisciplined internally. God had given him unusual strength and a specific calling. Yet Samson repeatedly followed his impulses. His physical strength could defeat enemies, but it could not compensate for the lack of self-control in his personal decisions. Eventually those choices caught up with him.

There is an important lesson here: gift does not replace character. Talent can open doors that character is not mature enough to keep open.

Paul therefore compares spiritual discipline to athletic training in 1 Corinthians 9. Athletes deny themselves certain things—not because those things are always evil, but because they have decided that the goal matters more than immediate comfort.

Hebrews 12:11 acknowledges: "No discipline seems pleasant at the time, but painful." But discipline eventually produces fruit.

Getting up when you would rather remain comfortable. Keeping your word. Controlling your temper. Managing money responsibly. Turning away from temptation. Finishing what you started. Making time for prayer. These ordinary decisions gradually build character.

Self-control is also fruit of the Holy Spirit. You are not fighting your impulses alone. God works within you as you deliberately choose obedience.

Supporting Scriptures: Judges 13–16; Hebrews 12:11; Proverbs 25:28; 2 Timothy 1:7; Titus 2:11–12

Reflection: Which area of my life requires greater self-control right now?

Prayer: Holy Spirit, develop discipline within me. Help me control my words, emotions, desires, habits, spending, time, and decisions. Give me strength to choose what is beneficial rather than simply what feels good in the moment. Amen.$day8$, 'Galatians 5:16-25; 1 Corinthians 9:24-27', 7),

  (v_course_id, 'Forgiveness and Freedom', $day9$Key Verse: Ephesians 4:32

Joseph had every human reason to hate his brothers. They betrayed him. They sold him. They allowed their father to believe he was dead.

Years later those same brothers stood before Joseph needing food. Joseph now possessed power. He could punish them. Instead, he eventually revealed himself and forgave them.

Genesis 50:19 records Joseph saying: "Am I in the place of God?"

Joseph understood something important. Forgiveness does not mean saying the wrong thing was acceptable. It means surrendering personal vengeance to God.

Romans 12:19 says, "Do not take revenge... 'It is mine to avenge; I will repay,' says the Lord."

Forgiveness and reconciliation are also not always identical. You can forgive someone while still establishing necessary boundaries. Trust may need to be rebuilt. Some relationships may never return to what they were.

But bitterness is different. Bitterness allows yesterday's injury to continue influencing today's heart. Hebrews 12:15 warns about a "bitter root" because roots grow underground before their consequences become visible.

Forgiveness therefore releases two people: the person you forgive from your personal demand for revenge, and you from continually carrying the offence.

Supporting Scriptures: Genesis 45:1–15; Genesis 50:15–21; Romans 12:17–21; Hebrews 12:14–15; Colossians 3:13

Reflection: Whose name immediately comes to mind when I think about forgiveness? What am I still carrying because of what happened?

Prayer: Father, You know the wounds I carry. Help me forgive without pretending that wrong was right. Remove bitterness from my heart. Give me wisdom regarding boundaries, reconciliation, and trust. I surrender vengeance to You and ask You to heal what has been damaged within me. Amen.$day9$, 'Ephesians 4:26-32; Matthew 6:14-15', 8),

  (v_course_id, 'Becoming a Man of Integrity', $day10$Key Verse: Proverbs 10:9

Joseph's greatest test may not have happened in prison. It happened when nobody seemed to be watching.

Potiphar's wife repeatedly tried to seduce him. Joseph could have rationalized it. He was far from home. His family would never know. But Joseph understood that integrity is ultimately about your relationship with God. He responded: "How then could I do such a wicked thing and sin against God?" — Genesis 39:9

Joseph ran. Sometimes the most spiritual thing you can do when facing temptation is not stand there proving how strong you are. It is leave.

Integrity is doing the right thing even when wrongdoing could remain hidden. Psalm 15 describes the person who walks blamelessly, speaks truthfully, keeps promises even when they hurt, and refuses corruption.

Character is built in private long before it becomes visible publicly. Jesus said in Luke 16:10: "Whoever can be trusted with very little can also be trusted with much." Before asking God for greater opportunities, ask whether your character can safely carry them.

Supporting Scriptures: Genesis 39:1–23; Luke 16:10; Proverbs 11:3; Proverbs 28:6; Psalm 101:2

Reflection: Is there anything in my private life that contradicts the person I present publicly?

Prayer: Father, make me trustworthy. Give me integrity when nobody is watching. Help me keep my word, admit when I am wrong, reject dishonest opportunities, and choose obedience over convenience. Build character in me that can carry the responsibilities You entrust to me. Amen.$day10$, 'Proverbs 10:9; Psalm 15:1-5', 9),

  (v_course_id, 'Faith Over Fear', $day11$Key Verse: Isaiah 41:10

David stood before a problem everyone else considered too big. Goliath had intimidated Israel's army for days. Experienced soldiers looked at the giant and saw defeat. David looked at the same giant and remembered God.

Before Goliath, there had been a lion. Before Goliath, there had been a bear. David remembered how God had helped him previously. He said: "The Lord who rescued me from the paw of the lion and the paw of the bear will rescue me..." — 1 Samuel 17:37

Faith remembers. Fear looks at the problem and asks: "What if I fail?" Faith looks backward and asks: "Has God carried me before?"

David still had to pick up the stones. He still had to walk toward Goliath. Faith did not remove responsibility. It gave David courage to act.

Isaiah 41:10 does not say, "Do not fear because nothing difficult will happen." God says: "Do not fear, for I am with you." The foundation of courage is God's presence.

Supporting Scriptures: 1 Samuel 17:32–50; Psalm 23:4; Psalm 56:3–4; Joshua 1:9; Romans 8:31

Reflection: What "giant" currently looks bigger than my faith? What previous situation can I remember where God carried me through?

Prayer: Father, I give You my fears about the future, failure, finances, relationships, responsibilities, and circumstances outside my control. Remind me of Your faithfulness. Give me courage to act wisely rather than allowing fear to paralyze me. Amen.$day11$, 'Isaiah 41:10-13; 2 Timothy 1:7', 10),

  (v_course_id, 'Wisdom for Decisions', $day12$Key Verse: James 1:5

Solomon had an extraordinary opportunity. God told him: "Ask for whatever you want me to give you." Imagine being given that question.

Solomon could have asked for wealth. Long life. Victory over enemies. Instead, he asked for wisdom. He understood that having responsibility without wisdom could become dangerous. God was pleased with his request and gave Solomon wisdom, along with blessings he had not requested.

James later tells believers: "If any of you lacks wisdom, you should ask God..." — James 1:5

We often ask God to change circumstances when perhaps we first need wisdom to navigate them. Wisdom asks better questions.

Not merely: "Can I do this?" But: "Should I?" Not merely: "Will this make money?" But: "What will this cost spiritually, relationally, and morally?" Not merely: "Is this opportunity open?" But: "Is this opportunity aligned with God's direction?"

Proverbs 14:12 warns that a way can seem right while ultimately leading somewhere destructive.

Therefore, pray. Read Scripture. Seek wise counsel. Examine your motives. And sometimes, wait. A delayed decision is often better than a permanent consequence produced by temporary emotion.

Supporting Scriptures: 1 Kings 3:5–14; Proverbs 3:5–7; Proverbs 11:14; Proverbs 14:12; Psalm 25:4–5

Reflection: Which decision currently requires wisdom rather than simply a quick answer?

Prayer: Father, give me wisdom. Protect me from decisions driven by pride, pressure, fear, anger, greed, or impatience. Give me discernment to recognize what is from You and courage to walk away from what is not. Direct my steps. Amen.$day12$, 'James 1:5-8; Proverbs 16:1-9', 11),

  (v_course_id, 'Becoming a Light to Others', $day13$Key Verse: Matthew 5:16

Jesus told His followers: "You are the light of the world." Light does not make noise about being light. It simply shines.

That is an important picture of Christian influence. People should not only hear what you believe. Eventually they should experience the evidence of it through your life.

Jesus told the story of the Good Samaritan in Luke 10. A wounded man was lying beside the road. Religious people passed him. Then a Samaritan stopped. He treated the man's wounds. Placed him on his own animal. Took him somewhere safe. Paid for his care. The Samaritan's compassion became practical.

James 2:17 warns that faith without works is dead. This does not mean good works save us. Rather, genuine faith eventually produces visible fruit.

How you treat employees. How you treat your family. How you speak to people who cannot benefit you. How you behave when angry. How you conduct business. How you respond when someone fails. These things become part of your testimony.

People may forget a sermon you shared. They often remember how you treated them.

Supporting Scriptures: Luke 10:25–37; James 2:14–18; John 13:34–35; Galatians 5:22–23; 1 Peter 2:12

Reflection: If someone studied my actions for one week without hearing my words, what would they conclude about my faith?

Prayer: Jesus, make my life evidence of Your presence. Give me compassion, patience, humility, generosity, and love. Help me serve people without constantly expecting recognition. Let my character point others toward You. Amen.$day13$, 'Matthew 5:13-16; Colossians 3:12-17', 12),

  (v_course_id, 'Surrendering the Future to God', $day14$Key Verse: Psalm 138:8

Abraham's journey began with an uncomfortable instruction. God told him: "Go from your country... to the land I will show you." — Genesis 12:1

Notice what God did not provide. Abraham did not receive the entire map. He received the next instruction.

That pattern appears repeatedly throughout Scripture. Israel followed a cloud and fire through the wilderness. The disciples followed Jesus without knowing exactly where the journey would lead. Paul traveled toward cities without knowing everything that awaited him. Faith often receives enough light for the next step, not the next ten years.

Proverbs 16:9 says: "In their hearts humans plan their course, but the Lord establishes their steps."

Planning is wise. But surrender means holding your plans with open hands. You may have an idea about where your career should go, what your finances should look like, what your family should become, what opportunities should appear, and how quickly certain things should happen. Some will happen exactly as expected. Others will not.

Psalm 138:8 gives us something greater than certainty about circumstances: "The Lord will fulfill his purpose for me." And Philippians 1:6 reminds us that the God who began a good work will continue it.

Your future does not require you to understand everything today. It requires faithfulness today. There will be another mountain after this one. Another opportunity. Another challenge. Another prayer. Another season.

The goal of these fourteen days was never simply to finish fourteen Bible studies. The goal is to develop a life that keeps seeking God on Day 15, Day 50, Day 500, and beyond.

Do not finish by saying only: "God, bless what I am planning." Finish by praying: "God, shape my plans around what You are doing."

Supporting Scriptures: Genesis 12:1–4; Proverbs 16:9; Psalm 37:23–24; Jeremiah 10:23; Romans 8:28; Hebrews 12:1–2

Reflection: What part of my future am I most afraid to surrender to God? If God changed some of my plans, would I still trust Him?

Prayer: Father, I surrender my future to You. I give You my ambitions, career, finances, relationships, family, dreams, plans, fears, and unanswered questions. Correct my direction when I am wrong. Close doors that should remain closed and give me courage when You open the right ones. Complete the work You have begun in me. Let my life accomplish Your purpose and bring glory to You. In Jesus' name, Amen.

How to use this plan: don't rush through it simply to mark each day as complete. Set aside roughly 25-30 minutes. Begin with prayer, read the main Scriptures in full, then work slowly through the devotion and look up the supporting Scriptures as they appear. Keep a journal beside you -- write down anything that stands out, answer the reflection question honestly, and finish with the prayer (then add your own words afterward). At the end of each day, write one sentence: "Today God is teaching me..." By Day 14, those fourteen statements will give you a useful picture of what God has been working on in your life.$day14$, 'Psalm 138:7-8; Philippians 1:6', 13);
end $$;
