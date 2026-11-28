-- Seeds the "Faith When You Cannot See the Way" 7-day Bible Study
-- course, provided directly by the client. Published immediately so it
-- shows on the app right away, same as the 14-day course in 00052.
-- Verse ranges use a plain hyphen rather than an en dash -- bible-api.com
-- (ScriptureRemoteDataSource) 404s on an en dash, so this is required
-- for the Scripture step to resolve each reference.
do $$
declare
  v_course_id uuid;
begin
  insert into public.bible_study_courses (title, description, is_published, sort_order)
  values (
    'Faith When You Cannot See the Way',
    'A 7-day study on trusting God through seasons of waiting, surrender, and the unseen.',
    true,
    (select coalesce(max(sort_order), -1) + 1 from public.bible_study_courses)
  )
  returning id into v_course_id;

  insert into public.bible_study_lessons (course_id, title, body, scripture_reference, sort_order) values

  (v_course_id, 'Faith When You Cannot See the Way', $d1$Main Scripture: Hebrews 11:1

"Now faith is the substance of things hoped for, the evidence of things not seen."

Supporting Scriptures:

2 Corinthians 5:7 — "For we walk by faith, not by sight."

Proverbs 3:5-6 — Trust in the Lord with all your heart rather than depending entirely on your own understanding. Acknowledge Him, and He will direct your path.

Psalm 37:5 — Commit your way to the Lord, trust Him, and He will act.

Faith becomes most important when you cannot see what God is doing.

It is easy to say, "I trust God," when everything is working according to plan. The real test comes when the answer has not arrived, the opportunity has not opened, finances are uncertain, relationships are complicated, or the future simply does not make sense.

Hebrews teaches us that faith deals with what we hope for even before we can see it. This means your current circumstances are not the complete story.

Think about Abraham. God called him to leave what was familiar without showing him the entire journey beforehand. Abraham had to move based on God's promise rather than complete information.

Sometimes God will give you enough light for the next step without showing you the entire road.

Do not mistake "I cannot see it" for "God is not doing anything."

God can be working in places you cannot see, preparing people you have not met, opening doors you do not yet know exist, and developing something within you before changing what is around you.

Reflection:

What situation in my life am I struggling to trust God with because I cannot see how it will work out? Am I allowing what I see to become more powerful than what God has said? Write down one situation you need to surrender to God today.

Prayer:

Father, I do not understand everything happening in my life, but I choose to trust You. When I cannot see the road ahead, help me walk by faith. Silence the fear that tells me everything must make sense before I can trust You. Direct my steps and remind me that You are already working ahead of me. I place my situation, my future, and my unanswered questions into Your hands. In Jesus' name, Amen.$d1$, 'Hebrews 11:1-6; 2 Corinthians 5:7', 0),

  (v_course_id, 'God Is Working Behind the Scenes', $d2$Main Scripture: Romans 8:28

"And we know that all things work together for good to them that love God..."

Supporting Scriptures:

Genesis 50:20 — What others intended for evil, God was able to use for good.

Isaiah 55:8-9 — God's thoughts and ways are higher than ours.

Philippians 1:6 — The God who began a good work in you will carry it through to completion.

Joseph's life is one of the clearest examples of God working through circumstances that initially make no sense.

Joseph had a dream from God, but instead of immediately stepping into that dream, he was betrayed by his brothers, sold into slavery, falsely accused and imprisoned.

Imagine Joseph sitting in prison remembering what God had shown him years earlier.

Nothing around him looked like the promise.

But God had not abandoned the plan.

The pit, Potiphar's house and the prison eventually became part of Joseph's journey toward the palace. What looked like interruptions became preparation.

You may currently be looking at something and asking, "God, how can anything good come from this?"

Romans 8:28 does not say everything that happens is good. It says God can work through all things for good.

The rejection may redirect you.

The delay may prepare you.

The closed door may protect you.

The difficult season may develop something in you that comfort never could.

Your responsibility is not to understand every piece of the puzzle. Your responsibility is to remain faithful while God puts the pieces together.

Reflection:

Think about a difficult experience from your past. Can you now identify something God taught you, protected you from, or developed within you through that experience? Now consider your current situation. What would change if you genuinely believed God was already working in it?

Prayer:

Lord, thank You that nothing in my life is wasted when it is placed in Your hands. Even when I cannot understand what is happening, help me believe that You are working. Take my disappointments, delays, mistakes and struggles and use them according to Your purpose. Give me the faith to trust the process while You prepare the outcome. In Jesus' name, Amen.$d2$, 'Romans 8:28-31; Genesis 50:20', 1),

  (v_course_id, 'Give God What You Cannot Control', $d3$Main Scripture: 1 Peter 5:7

"Casting all your care upon him; for he careth for you."

Supporting Scriptures:

Philippians 4:6-7 — Instead of being consumed by anxiety, bring everything to God through prayer and thanksgiving.

Matthew 6:31-34 — Do not become consumed by tomorrow; your heavenly Father knows what you need.

Psalm 55:22 — Cast your burden upon the Lord, and He will sustain you.

Sometimes we pray about something and then immediately pick the worry back up.

We say, "God, I give this to You," but spend the rest of the day calculating every possible outcome.

Surrender means recognizing the difference between your responsibility and God's responsibility.

You can prepare. You can work. You can apply. You can apologize. You can plan. You can pray.

But you cannot control every person, opportunity, outcome or tomorrow.

That belongs to God.

Jesus taught that worrying about tomorrow does not give us control over tomorrow. Instead, it steals strength from today.

Faith says: "I will do what God has placed in my hands, and I will trust Him with what remains outside my hands."

There is tremendous freedom in that decision.

Reflection:

What am I currently trying to control that actually belongs in God's hands? What practical action is genuinely my responsibility? What outcome do I need to surrender? Today, write down what is your responsibility and what is God's responsibility.

Prayer:

Father, I surrender what I cannot control. Forgive me for carrying burdens You never asked me to carry alone. Give me wisdom to handle my responsibilities faithfully and faith to leave the outcome with You. Replace my anxiety with Your peace. I trust that You care about every detail of my life. In Jesus' name, Amen.$d3$, '1 Peter 5:6-7; Philippians 4:6-7', 2),

  (v_course_id, 'Trust God in the Waiting', $d4$Main Scripture: Isaiah 40:31

"But they that wait upon the LORD shall renew their strength..."

Supporting Scriptures:

Psalm 27:14 — Wait for the Lord; be strong and courageous.

Habakkuk 2:3 — Though the vision seems delayed, wait for it; it will come at its appointed time.

Ecclesiastes 3:11 — God makes everything beautiful in its proper time.

Waiting can make you question what you once believed.

You prayed. You believed. You expected something to happen.

And then nothing.

Days become weeks. Weeks become months. Sometimes months become years.

But God's silence does not automatically mean God's absence.

A seed buried underground may look like nothing is happening. Yet beneath the surface, roots are forming before anything appears above the ground.

Some seasons are like that spiritually.

God may be strengthening your character before increasing your responsibility. He may be preparing the opportunity while simultaneously preparing you for it.

David was anointed king long before he sat on the throne.

The promise was real, but there was a process between anointing and appointment.

Do not abandon what God is developing because you are frustrated with how long development takes.

Waiting with God is not wasted time.

Reflection:

What have I been waiting on God for? Has waiting caused me to become discouraged, impatient or doubtful? Ask yourself: "What might God be developing in me while I wait?" Patience? Discipline? Wisdom? Character? Dependence on Him?

Prayer:

Lord, waiting is difficult when I desperately want an answer. Give me strength not to move ahead of You simply because I am impatient. Teach me to recognize what You are developing in me during this season. Renew my strength and help me trust that Your timing is not careless or accidental. I believe You know the right time. In Jesus' name, Amen.$d4$, 'Isaiah 40:28-31; Psalm 27:13-14', 3),

  (v_course_id, 'Faith That Moves Before the Answer Comes', $d5$Main Scripture: James 2:17

"Even so faith, if it hath not works, is dead, being alone."

Supporting Scriptures:

Joshua 3:13-17 — The Jordan began to open as the priests carrying the Ark stepped into the water.

Hebrews 11:8 — Abraham obeyed God's call and went even though he did not know exactly where he was going.

Proverbs 16:3 — Commit your work to the Lord, and your plans will be established.

Faith is not sitting still and expecting God to do everything for you.

Biblical faith produces action.

When Israel needed to cross the Jordan River, the priests were instructed to step toward the water. The miracle followed their obedience.

There are moments when you pray and wait.

There are also moments when you pray and move.

You may be asking God for employment while refusing to submit applications.

You may be asking Him to grow your business while avoiding the difficult work required.

You may be asking Him to repair a relationship while refusing to initiate an honest conversation.

Faith does not eliminate action. Faith gives action direction.

Ask God: "What is the next faithful step?"

You do not necessarily need the entire plan.

Take the step God has made clear. Then trust Him with the next one.

Reflection:

What have I been praying about without taking the action that is already available to me? What is one practical step I can take today? Write it down and commit to doing it.

Prayer:

Father, give me faith that produces obedience. Show me where I need to stop hesitating and start moving. Give me courage to take the next step even when I cannot see the entire journey. Guide my decisions so that my actions remain aligned with Your will. I will do what I can and trust You to do what only You can do. In Jesus' name, Amen.$d5$, 'James 2:14-26; Joshua 3:14-17', 4),

  (v_course_id, 'Nothing Is Too Hard for God', $d6$Main Scripture: Jeremiah 32:27

"Behold, I am the LORD, the God of all flesh: is there any thing too hard for me?"

Supporting Scriptures:

Luke 1:37 — Nothing will be impossible with God.

Matthew 19:26 — What is impossible with people is possible with God.

Ephesians 3:20 — God is able to do exceedingly abundantly above what we ask or imagine according to His power working within us.

Sometimes the problem becomes so large in our minds that our view of God becomes small.

We calculate the money required. We calculate the probability. We calculate our resources. We calculate who could help us.

And eventually we conclude: "There is no way."

That may be true from a human perspective.

But Scripture repeatedly shows God entering situations where human ability has reached its limit.

Israel faced the Red Sea. David faced Goliath. Daniel faced lions. The disciples faced thousands of hungry people with almost no food. Lazarus had already died.

Again and again, God demonstrated that human limitation does not define divine possibility.

Faith does not mean pretending the problem is small.

Faith means remembering God is greater than the problem.

Reflection:

What situation have I mentally labelled "impossible"? Have I been measuring God's ability according to my resources? Today, replace "I don't know how this can work" with "I don't know how God will do it, but I know He is able."

Prayer:

Almighty God, forgive me for allowing the size of my problem to become greater in my mind than the greatness of my God. You are not limited by what limits me. Strengthen my faith. Where I see impossibility, help me remember Your power. I will not dictate how You must answer, but I trust that You are able to accomplish Your purpose in my life. In Jesus' name, Amen.$d6$, 'Jeremiah 32:17-27; Ephesians 3:20-21', 5),

  (v_course_id, 'God Will Work It Out', $d7$Main Scripture: Psalm 138:8

"The LORD will perfect that which concerneth me..."

Supporting Scriptures:

Philippians 1:6 — God who began His good work in you will continue it until completion.

Romans 8:31 — "If God be for us, who can be against us?"

Psalm 46:10 — "Be still, and know that I am God."

Isaiah 41:10 — Do not fear, because God is with you; He will strengthen, help and uphold you.

After six days of learning about faith, surrender, waiting and obedience, today comes down to one truth: God is faithful.

You may still not have the answer.

The situation you started praying about on Day 1 may still look exactly the same.

But perhaps something else has changed: you.

Faith does not always begin with God changing the circumstances.

Sometimes God first changes the person standing inside the circumstances.

You become calmer. You stop panicking. You pray differently. You become more patient. You recognize that your future does not depend entirely upon your ability to control everything.

Psalm 138:8 gives us confidence that God remains involved in what concerns His children.

So finish this study without demanding that God prove Himself according to your deadline.

Instead say: "Father, whether You change this today, tomorrow or later, I trust You. Give me wisdom to recognize Your direction, courage to obey You and patience to wait when You tell me to wait."

That is mature faith. Not faith in a particular outcome. Faith in God Himself.

Reflection:

Look back at the situation you wrote down on Day 1. What has God taught you about faith this week? What fear do you need to release permanently? What action is God asking you to take? Where have you already seen evidence of God working? Finally, write your own declaration: "God, I trust You with this. I may not understand how it will work out, but I believe You are with me. I will remain faithful, obedient and patient while You lead me."

Prayer:

Father, thank You for carrying me through these seven days. I place my plans, family, work, finances, relationships, dreams, disappointments and future into Your hands. Strengthen my faith when circumstances tell me to doubt. Give me peace when I have no answers. Give me patience when I must wait and courage when You tell me to move. I believe You are working even when I cannot see it. Close doors that are not Your will. Open the doors that align with Your purpose. Redirect me when I am heading in the wrong direction. Protect me from decisions driven by fear and impatience. Finish the work You have begun in me. I do not know everything tomorrow holds, but I know the One who holds tomorrow. I trust You. I believe You. And I know You are able to work it out according to Your purpose. In Jesus' mighty name, Amen.$d7$, 'Psalm 138:7-8; Philippians 1:6', 6);
end $$;
