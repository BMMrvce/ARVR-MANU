-- ============================================================================
-- SEED DATA: Monuments, Stories, Quiz Templates & Questions
-- AR Folk Heritage Platform
-- Run this AFTER the complete migration script in SQL Editor
-- ============================================================================
-- Monument titles are chosen to match ARViewer.tsx modelConfigs keys:
--   "Taj Mahal"        → taj-mahal        → /models/3d_taj_mahal.glb
--   "Hampi Ruins"      → hampi-ruins      → /models/Hampi Chariot.glb
--   "Belur Temple"     → belur-temple     → /models/belur.glb
--   "Golconda Fort"    → golconda-fort    → /models/create_golconda_fort.glb
--   "Konark Sun Temple"→ konark-sun-temple→ /models/konark.glb
--   "Qutub Minar"      → qutub-minar      → /models/qutubminar.glb
-- ============================================================================

DO $$
DECLARE
  v_admin_id      UUID;

  -- Monument IDs
  v_taj_id        UUID;
  v_hampi_id      UUID;
  v_belur_id      UUID;
  v_golconda_id   UUID;
  v_konark_id     UUID;
  v_qutub_id      UUID;

  -- Quiz Template IDs
  v_quiz_taj_id       UUID;
  v_quiz_hampi_id     UUID;
  v_quiz_belur_id     UUID;
  v_quiz_golconda_id  UUID;
  v_quiz_konark_id    UUID;
  v_quiz_qutub_id     UUID;

BEGIN
  -- Get admin user
  SELECT id INTO v_admin_id
  FROM auth.users
  WHERE email = 'kumarmanojkumarp@gmail.com'
  LIMIT 1;

  IF v_admin_id IS NULL THEN
    RAISE EXCEPTION 'Admin user not found. Please sign up first with kumarmanojkumarp@gmail.com';
  END IF;

  -- ============================================================================
  -- 1. MONUMENTS
  -- ============================================================================

  INSERT INTO public.monuments
    (title, location, image_url, era, description, latitude, longitude, category, significance, is_published, created_by)
  VALUES (
    'Taj Mahal',
    'Agra, Uttar Pradesh',
    '/placeholder.svg',
    '1632–1653 CE',
    'The Taj Mahal is an ivory-white marble mausoleum on the right bank of the river Yamuna in Agra, India. It was commissioned in 1632 by the Mughal emperor Shah Jahan to house the tomb of his favourite wife, Mumtaz Mahal.

Construction of the mausoleum was essentially completed in 1643, but work continued on other phases of the project for another 10 years. The Taj Mahal complex is believed to have been completed in its entirety in 1653 at a cost estimated at the time to be around 32 million rupees.

The construction project employed some 20,000 artisans under the guidance of a board of architects led by the court architect Ustad Ahmad Lahauri. Precious gems were inlaid into the marble — lapis lazuli from Afghanistan, jade from China, turquoise from Tibet, and carnelian from Arabia. The white marble was transported by a fleet of 1,000 elephants from the Makrana quarries of Rajasthan.

The Taj Mahal was designated a UNESCO World Heritage Site in 1983 for being "the jewel of Muslim art in India and one of the universally admired masterpieces of the world''s heritage." It is one of the Seven Wonders of the World.',
    27.17510000, 78.04210000,
    'Mausoleum',
    'UNESCO World Heritage Site and one of the Seven Wonders of the World. The finest example of Mughal architecture blending Indian, Persian, and Islamic styles.',
    true, v_admin_id
  ) RETURNING id INTO v_taj_id;

  INSERT INTO public.monuments
    (title, location, image_url, era, description, latitude, longitude, category, significance, is_published, created_by)
  VALUES (
    'Hampi Ruins',
    'Hampi, Karnataka',
    '/placeholder.svg',
    '14th–16th Century CE',
    'Hampi is located along the Tungabhadra River and was the site of the medieval Hindu Kingdom of Vijayanagara. The city of Vijayanagara was established in 1336 CE and grew to become one of the largest cities in the world during the 15th century, with a population of up to 500,000 people.

The Vittala Temple, with its famous stone chariot and musical pillars, is the most celebrated monument at Hampi. The stone chariot is one of the best examples of Vijayanagara architecture — a granite chariot dedicated to Garuda, the divine vehicle of Lord Vishnu. The wheels were once capable of turning, and visitors could spin them as a sacred act.

The temple''s Ranga Mantapa (musical hall) contains 56 slender granite pillars that produce musical notes when tapped — each pillar carved to represent a different musical instrument emitting one of the seven notes of the Indian classical scale.

Portuguese trader Domingo Paes, who visited in 1520 CE, described the city as "as large as Rome" with markets selling silks, spices, and precious gems. In 1565 the empire fell to the Deccan Sultanates and the city was looted and burned for six months. Hampi was declared a UNESCO World Heritage Site in 1986.',
    15.33500000, 76.46000000,
    'Archaeological Site',
    'UNESCO World Heritage Site. Former capital of the Vijayanagara Empire featuring the iconic stone chariot, musical pillars, and over 1,600 surviving remains of temples and palaces.',
    true, v_admin_id
  ) RETURNING id INTO v_hampi_id;

  INSERT INTO public.monuments
    (title, location, image_url, era, description, latitude, longitude, category, significance, is_published, created_by)
  VALUES (
    'Belur Temple',
    'Belur, Hassan District, Karnataka',
    '/placeholder.svg',
    '12th Century CE (1117 CE)',
    'The Chennakeshava Temple at Belur is a masterpiece of Hoysala architecture, built by King Vishnuvardhana in 1117 CE to commemorate his victory over the Cholas at the Battle of Talakad. Construction took over 103 years, spanning the reigns of three Hoysala kings.

The temple is dedicated to Vishnu (Chennakeshava means "handsome Keshava") and stands on a star-shaped platform richly decorated with intricate carvings. The outer walls are divided into seven horizontal bands: elephants at the base (stability), lions (courage), scrolling vines (fertility), horses (speed), a narrative frieze of scenes from the Ramayana and Mahabharata, monsters and makaras, and gods and celestial beings at the top.

Among the finest carvings are the 42 Shilabalikas — bracket figures of celestial women shown in graceful poses, playing instruments, applying makeup, dancing, and holding mirrors. The most famous is the "Darpana Sundari" (beauty with the mirror), carved with such lifelike precision that she appears to breathe.

The temple has been in continuous worship for over 900 years. The Belur and Halebid temples are being considered for UNESCO World Heritage Status.',
    13.16380000, 75.86420000,
    'Hindu Temple',
    'A masterpiece of Hoysala architecture. Features 42 unique Shilabalika sculptures and intricate carvings that took over a century to complete. In continuous worship for 900+ years.',
    true, v_admin_id
  ) RETURNING id INTO v_belur_id;

  INSERT INTO public.monuments
    (title, location, image_url, era, description, latitude, longitude, category, significance, is_published, created_by)
  VALUES (
    'Golconda Fort',
    'Hyderabad, Telangana',
    '/placeholder.svg',
    '13th–17th Century CE',
    'Golconda Fort is a historic citadel in Hyderabad, Telangana. Originally built as a mud fort by the Kakatiya dynasty in the early 13th century, it was captured and dramatically expanded by the Qutb Shahi dynasty between the 16th and 17th centuries into one of the most formidable forts in India.

The name Golconda means "Shepherd''s Hill" in Telugu. The fort served as the capital of the Qutb Shahi kingdom and was for nearly two centuries the world''s only known source of diamonds. The legendary Koh-i-Noor (now in the British Crown Jewels), Hope Diamond, and Regent Diamond all originated from Golconda''s mines.

The fort is renowned for its acoustic system — a clap at the main entrance gate (Fateh Darwaza) can be heard clearly at the topmost palace nearly a kilometre away. This was a deliberate security feature, achieved through the dome-shaped grand arch that amplifies and channels sound through hollow chambers.

The fort also features a sophisticated water supply system designed by Persian engineers, with Persian wheels and terracotta pipes that carried fresh water to every level of the fort. Eight gates, numerous palaces, halls, temples, and mosques are spread across the complex.',
    17.38330000, 78.40110000,
    'Fort',
    'Historic diamond trading centre and military fortress. Famous for its acoustic system (a clap at the entrance is heard 1 km away at the hilltop) and as the source of the Koh-i-Noor diamond.',
    true, v_admin_id
  ) RETURNING id INTO v_golconda_id;

  INSERT INTO public.monuments
    (title, location, image_url, era, description, latitude, longitude, category, significance, is_published, created_by)
  VALUES (
    'Konark Sun Temple',
    'Konark, Odisha',
    '/placeholder.svg',
    '13th Century CE (1250 CE)',
    'The Konark Sun Temple is a 13th-century CE Hindu temple at Konark, about 35 kilometres northeast of Puri on the coastline of Odisha. The temple was built by King Narasimhadeva I of the Eastern Ganga dynasty around 1250 CE.

The temple was conceived as a massive chariot of the Sun God Surya with 24 wheels — each about 3 metres in diameter with elaborately carved spokes — pulled by seven horses. The 24 wheels represent the 12 months of the Hindu calendar (12 pairs), and the 8 spokes in each wheel represent the 8 prahars (3-hour divisions) of the day. This makes each wheel a functional sundial accurate to the minute.

The temple is also known as the "Black Pagoda" — sailors navigating the Bay of Bengal used it as a landmark, and its magnetic iron structure interfered with compass needles. The original shikhara (spire) rose 70 metres but collapsed in the 18th century, possibly due to a lightning strike. The Archaeological Survey of India filled the surviving sanctum with sand in 1903 to prevent further collapse.

The temple is famous for its erotic sculptures, an important part of the Kalinga school of art, and was designated a UNESCO World Heritage Site in 1984.',
    19.88760000, 86.09480000,
    'Hindu Temple',
    'UNESCO World Heritage Site. Designed as a colossal chariot of the Sun God with 24 carved wheels that function as sundials accurate to the minute. Used as a navigation landmark by Bay of Bengal sailors.',
    true, v_admin_id
  ) RETURNING id INTO v_konark_id;

  INSERT INTO public.monuments
    (title, location, image_url, era, description, latitude, longitude, category, significance, is_published, created_by)
  VALUES (
    'Qutub Minar',
    'Mehrauli, New Delhi',
    '/placeholder.svg',
    '1193–1368 CE',
    'The Qutub Minar is a 72.5-metre-tall minaret and the world''s tallest brick minaret. It forms part of the Qutb complex, a UNESCO World Heritage Site in the Mehrauli area of New Delhi. Construction was begun by Qutb ud-Din Aibak, founder of the Delhi Sultanate, in 1193 CE. His successor Iltutmish added three more storeys, and in 1368 Firoz Shah Tughlaq constructed the fifth and final storey after lightning damaged the original top.

The minar is made of fluted red sandstone covered with intricate carvings and verses from the Quran. It has a diameter of 14.3 metres at the base tapering to 2.7 metres at the top, with a staircase of 379 steps inside.

The tower draws from three distinct traditions: the fluted shafts come from the minarets of Ghazni in Afghanistan; the calligraphic bands of Quranic verses are in the Persian tradition; the corbelled balconies with bracket supports shaped like bells and chains are purely Indian.

The Qutb complex also includes the Quwwat-ul-Islam mosque (the first mosque built in Delhi) and the famous Iron Pillar of Delhi — a 7-metre-tall ancient pillar that has been rust-free for over 1,600 years, thanks to a protective coating of "misawite" that 4th-century CE metallurgists achieved without modern technology.',
    28.52450000, 77.18550000,
    'Minaret',
    'UNESCO World Heritage Site and the world''s tallest brick minaret at 72.5m. Built over 175 years by successive Delhi Sultanate rulers. The complex includes the rust-free Iron Pillar from 4th century CE.',
    true, v_admin_id
  ) RETURNING id INTO v_qutub_id;

  -- ============================================================================
  -- 2. STORIES (2 approved stories per monument)
  -- ============================================================================

  -- TAJ MAHAL
  INSERT INTO public.stories (monument_id, user_id, title, content, author_name, status) VALUES (
    v_taj_id, v_admin_id,
    'The Love That Built a Wonder',
    'Emperor Shah Jahan''s love for his wife Mumtaz Mahal was the stuff of legends. When she passed away in 1631 during the birth of their 14th child, the Emperor was so grief-stricken that his hair reportedly turned white overnight. To immortalize her memory, he commissioned the most magnificent tomb the world had ever seen.

Over 20,000 artisans from across India, Persia, and Central Asia were brought together for this colossal undertaking. Precious gems were inlaid into the marble — lapis lazuli from Afghanistan, jade and crystal from China, turquoise from Tibet, and carnelian from Arabia.

Some accounts say that Shah Jahan had planned a twin black marble mausoleum for himself across the Yamuna, connected by a silver bridge. Whether or not this is true, he ultimately rests beside Mumtaz in the crypt below the Taj — the only asymmetry in a monument built on perfect symmetry.',
    'Raza Khan', 'approved'
  );

  INSERT INTO public.stories (monument_id, user_id, title, content, author_name, status) VALUES (
    v_taj_id, v_admin_id,
    'Secrets in the Marble',
    'Few visitors realize that the four minarets surrounding the Taj Mahal dome are deliberately built leaning slightly outward. This was not a flaw — it was a masterstroke of engineering. If an earthquake were to topple them, they would fall away from the central tomb, protecting the sacred crypt.

The Taj Mahal also plays remarkable tricks with light. At dawn the marble glows a gentle pink. At midday it appears blinding white. As dusk approaches it takes on a golden hue. On full moon nights it shimmers like a pearl. The changing colors reflect the ever-changing moods of a woman — which was Shah Jahan''s poetic intent.

Archaeologists have discovered that the gardens of the Taj were once far more colorful than the manicured lawns we see today. Historical records describe a riot of flowering trees, fruit orchards, and ornamental plants that transformed the garden into a literal paradise on earth, mirroring the Islamic concept of Jannat.',
    'Priya Sharma', 'approved'
  );

  -- HAMPI RUINS
  INSERT INTO public.stories (monument_id, user_id, title, content, author_name, status) VALUES (
    v_hampi_id, v_admin_id,
    'The Stone Chariot That Stopped Time',
    'The Stone Chariot of Vittala Temple is one of India''s most photographed monuments. Standing over 4 metres tall with elaborately carved wheels, elephants, and decorative motifs, this granite chariot appears as if it could begin moving at any moment.

During the height of the Vijayanagara Empire in the 15th century, Hampi was a city of extraordinary wealth. Portuguese trader Domingo Paes, who visited in 1520 CE, described it as "as large as Rome" with markets selling silks, spices, and precious gems.

The chariot was built as an act of devotion to Garuda, the divine vehicle of Lord Vishnu. The wheels were once capable of turning — visitors could spin them as a sacred act. During the devastating Battle of Talikota in 1565, the Vijayanagara Empire fell. The city was looted and burned for six months. The chariot survived, frozen in time, a silent witness to a civilization''s rise and fall.',
    'Anand Murthy', 'approved'
  );

  INSERT INTO public.stories (monument_id, user_id, title, content, author_name, status) VALUES (
    v_hampi_id, v_admin_id,
    'Musical Pillars of Vittala Temple',
    'Among the wonders of Hampi is the Vittala Temple''s Ranga Mantapa (musical hall), whose 56 slender granite pillars produce musical notes when tapped. Each pillar is carved to represent a different musical instrument and emits a distinct sound — Sa, Re, Ga, Ma, Pa, Dha, Ni — the seven notes of the Indian classical scale.

The British, during their colonial period, were so baffled by this phenomenon that they cut two pillars to see what was inside. They found them hollow, with a chamber-like interior. No one fully understands how the sculptors achieved this acoustic feat over 500 years ago.

The main gopura (gateway tower) of the Vittala Temple once rose over 30 metres but was destroyed in the 1565 sack. What remains today is still breathtaking — intricate carvings of mythological scenes, celestial musicians, and elaborate ceiling paintings that archaeologists are still working to restore.',
    'Kavitha Rao', 'approved'
  );

  -- BELUR TEMPLE
  INSERT INTO public.stories (monument_id, user_id, title, content, author_name, status) VALUES (
    v_belur_id, v_admin_id,
    'The Temple That Took 103 Years to Build',
    'The Chennakeshava Temple at Belur is a living monument to human patience and devotion. Construction began in 1117 CE under King Vishnuvardhana to celebrate his victory over the Cholas, but the temple took over 103 years to complete — spanning the reigns of three successive Hoysala kings.

The artisans who worked on this temple devoted their entire lives, and in many cases their children''s lives, to this single structure. The temple has been in continuous worship for over 900 years.

One of its most remarkable features is the "Shilabalikas" — 42 bracket figures of celestial women at the beam level of the outer walls. Each Shilabalika is unique, shown in different poses: playing musical instruments, applying makeup, playing with parrots, dancing. They are considered some of the finest sculptures ever created in India, their expressions so lifelike that visitors stand in silent wonder for minutes at a time.',
    'Suresh Hoysala', 'approved'
  );

  INSERT INTO public.stories (monument_id, user_id, title, content, author_name, status) VALUES (
    v_belur_id, v_admin_id,
    'The Dancer in Stone',
    'Among all the carvings at the Belur Temple, one figure stands out above all others: the "Darpana Sundari" — the beauty with the mirror. She stands barely 60 centimetres tall, carved into the wall at eye level, and catches the attention of every visitor.

The figure shows a young woman looking into a small mirror. Her jewelry, her expression of self-admiration, the slight tilt of her head — all captured in chlorite stone with such precision that she seems to breathe. Historians believe she may be a portrait of a real woman, perhaps a queen or court dancer who lived nine centuries ago.

The temple''s outer walls are divided into seven decorative bands, each telling a story. The lowest band shows elephants — representing stability. Above that are lions — courage. Then scrolling vines — fertility. Then horses — speed. Then a narrative frieze with scenes from the Ramayana and Mahabharata. Then monsters and makaras — the unknown. And at the top, the gods, goddesses, and celestial beings like the Darpana Sundari — representing the divine.',
    'Meera Devi', 'approved'
  );

  -- GOLCONDA FORT
  INSERT INTO public.stories (monument_id, user_id, title, content, author_name, status) VALUES (
    v_golconda_id, v_admin_id,
    'The Whispering Walls of Golconda',
    'To enter Golconda Fort is to walk through one of history''s great acoustic marvels. At the main entrance gate — the Fateh Darwaza — guards would clap once. That single clap would travel up the fort''s hollow walls and passages, arriving clearly at the Bala Hissar palace at the summit nearly a kilometre away, warning the king of visitors.

This system, built by the Qutb Shahi architects in the 16th century, was so sophisticated that it could not be recreated with modern materials for decades. The secret lay in the dome-shaped structure of the grand arch at the entrance, which amplified and channeled sound through a series of hollow chambers.

The fort also housed one of history''s most extraordinary treasure chambers. For nearly two centuries, Golconda was the world''s only known source of diamonds. The legendary Koh-i-Noor diamond (now part of the British Crown Jewels), the Hope Diamond, the Dresden Green, and the Regent Diamond all originated from mines in Golconda''s territory.',
    'Ibrahim Khan', 'approved'
  );

  INSERT INTO public.stories (monument_id, user_id, title, content, author_name, status) VALUES (
    v_golconda_id, v_admin_id,
    'The Last Stand of Abul Hasan',
    'The final chapter of Golconda Fort''s independent existence is one of history''s most dramatic sieges. In 1687, Mughal Emperor Aurangzeb surrounded the fort with an army of 80,000 soldiers. Inside, Sultan Abul Hasan Tana Shah refused to surrender, trusting in the fort''s impregnable design.

For eight months Aurangzeb''s forces tried everything — tunneling under the walls, battering the gates, cutting off water supplies. The fort held. Its water supply system, designed by Persian engineers, drew water from surrounding hills through Persian wheels and terra cotta pipes, providing fresh water to every level.

In the end it was not force but treachery that opened the gates. A general within the fort, allegedly bribed by the Mughals, opened a back gate in the dead of night. Aurangzeb''s soldiers flooded in. Abul Hasan was captured but treated respectfully — Aurangzeb reportedly admired his courage. The sultan spent the rest of his life in Daulatabad Fort prison, composing poetry about his lost kingdom.',
    'Fatima Begum', 'approved'
  );

  -- KONARK SUN TEMPLE
  INSERT INTO public.stories (monument_id, user_id, title, content, author_name, status) VALUES (
    v_konark_id, v_admin_id,
    'The Black Pagoda of the Sailors',
    'For centuries, sailors navigating the treacherous waters of the Bay of Bengal used the Konark Sun Temple as their guiding landmark. They called it the "Black Pagoda" because its dark silhouette stood out against the sky, and its magnetic iron structure interfered with their compass needles — leading some sailors to a safe landing and others to shipwreck.

Built by King Narasimhadeva I in 1250 CE, the temple was conceived as the cosmic chariot of Surya, the Sun God. Its 24 giant wheels, each 3 metres in diameter and intricately carved, are actually functional sundials. By measuring the angle of a wheel''s shadow, an observer can determine the time of day to the nearest minute.

The 12 pairs of wheels represent the 12 months of the Hindu calendar, the 8 spokes in each wheel represent the 8 prahars (3-hour divisions) of the day, and the 7 horses pulling the chariot represent the 7 days of the week. Every detail was a deliberate mathematical and astronomical calculation.',
    'Bimal Patra', 'approved'
  );

  INSERT INTO public.stories (monument_id, user_id, title, content, author_name, status) VALUES (
    v_konark_id, v_admin_id,
    'The 12,000 Workers and the Unfinished Spire',
    'According to local legend, 12,000 workers labored for 12 years to build the Konark Temple. The master architect was Bisu Maharana, whose young son Dharmapada was also among the workers. On the 12th year, the workers faced a catastrophic problem: the massive capstone atop the main tower could not be placed. Without it, the temple could not be consecrated.

Dharmapada, a young prodigy who had never seen his father, arrived at the site on the last day. He climbed to the top of the tower and placed the capstone correctly, saving the project. But he knew that without understanding how a 13-year-old had solved what master engineers could not, the other workers might be executed by the king. So Dharmapada jumped from the top of the tower.

Whether legend or history, the temple''s original 70-metre shikhara (spire) no longer stands. The main tower collapsed — possibly due to a lightning strike — sometime in the 18th century. The Archaeological Survey of India filled the surviving sanctum with sand and sealed it in 1903 to prevent further collapse.',
    'Saraswati Nanda', 'approved'
  );

  -- QUTUB MINAR
  INSERT INTO public.stories (monument_id, user_id, title, content, author_name, status) VALUES (
    v_qutub_id, v_admin_id,
    'The Iron Pillar That Defied Rust',
    'In the courtyard of the Qutb complex stands one of the world''s greatest metallurgical mysteries: a 7-metre-tall iron pillar that has remained virtually rust-free for over 1,600 years. It was erected during the reign of Chandragupta II (375–414 CE), over 700 years before the Qutub Minar was built.

The pillar is 98% pure iron — a purity that modern production could barely achieve until the 19th century. Scientists studying it discovered a thin film of "misawite," a compound of iron, oxygen, and hydrogen, which protects it from corrosion. How ancient metallurgists achieved this remains a subject of active research.

A tradition says that if you stand with your back against the pillar and can wrap your arms around it, your wish will come true. The pillar was eventually protected by a fence after years of embraces. The inscription on the pillar, written in the Brahmi script, describes the military conquests of a king referred to as "Chandra" — widely believed to be Chandragupta II.',
    'Rajiv Gupta', 'approved'
  );

  INSERT INTO public.stories (monument_id, user_id, title, content, author_name, status) VALUES (
    v_qutub_id, v_admin_id,
    'How a Tower Changed Architecture Forever',
    'When Qutb ud-Din Aibak began construction of the Qutub Minar in 1193, he was doing more than building a minaret. He was beginning one of the world''s first experiments in Islamic architecture on the Indian subcontinent.

The minar draws from three distinct traditions. The fluted (corrugated) shafts come from the minarets of Ghazni in Afghanistan. The intricate calligraphic bands of Quranic verses are in the Persian tradition. But the corbelled balconies with bracket supports shaped like bells and chains are purely Indian — borrowed from the Hindu and Jain temples that stood on this very ground before the mosque was built.

The first storey, built by Qutb ud-Din, uses red sandstone. The third storey, built by Iltutmish, introduced white marble. The fifth storey, rebuilt by Firoz Shah Tughlaq after lightning damage, shows the architectural vocabulary of a later era. The Minar is thus not just a monument — it is a geological record of three centuries of cultural evolution.',
    'Neha Verma', 'approved'
  );

  -- ============================================================================
  -- 3. QUIZ TEMPLATES (1 per monument)
  -- ============================================================================

  INSERT INTO public.quiz_templates (monument_id, title, description, difficulty, is_active, created_by)
  VALUES (v_taj_id, 'Taj Mahal Quiz', 'Test your knowledge about the Taj Mahal and Mughal history', 'medium', true, v_admin_id)
  RETURNING id INTO v_quiz_taj_id;

  INSERT INTO public.quiz_templates (monument_id, title, description, difficulty, is_active, created_by)
  VALUES (v_hampi_id, 'Hampi Heritage Quiz', 'Explore the Vijayanagara Empire through this quiz', 'medium', true, v_admin_id)
  RETURNING id INTO v_quiz_hampi_id;

  INSERT INTO public.quiz_templates (monument_id, title, description, difficulty, is_active, created_by)
  VALUES (v_belur_id, 'Belur Temple Quiz', 'Discover the Hoysala architecture of Belur Temple', 'hard', true, v_admin_id)
  RETURNING id INTO v_quiz_belur_id;

  INSERT INTO public.quiz_templates (monument_id, title, description, difficulty, is_active, created_by)
  VALUES (v_golconda_id, 'Golconda Fort Quiz', 'Uncover the secrets of the historic Golconda Fort', 'medium', true, v_admin_id)
  RETURNING id INTO v_quiz_golconda_id;

  INSERT INTO public.quiz_templates (monument_id, title, description, difficulty, is_active, created_by)
  VALUES (v_konark_id, 'Konark Sun Temple Quiz', 'Test your knowledge about the Sun Temple of Konark', 'hard', true, v_admin_id)
  RETURNING id INTO v_quiz_konark_id;

  INSERT INTO public.quiz_templates (monument_id, title, description, difficulty, is_active, created_by)
  VALUES (v_qutub_id, 'Qutub Minar Quiz', 'How well do you know the Qutub Minar complex?', 'medium', true, v_admin_id)
  RETURNING id INTO v_quiz_qutub_id;

  -- ============================================================================
  -- 4. QUIZ QUESTIONS (5 per monument, 30 total)
  -- ============================================================================

  -- TAJ MAHAL
  INSERT INTO public.quiz_questions (quiz_template_id, question, options, correct_answer, explanation, order_index) VALUES
  (v_quiz_taj_id,
    'Who commissioned the Taj Mahal?',
    '["Akbar", "Shah Jahan", "Aurangzeb", "Humayun"]', 1,
    'Shah Jahan commissioned the Taj Mahal in 1632 CE in memory of his beloved wife Mumtaz Mahal.',
    1),
  (v_quiz_taj_id,
    'In which year was the Taj Mahal designated a UNESCO World Heritage Site?',
    '["1978", "1983", "1990", "1972"]', 1,
    'The Taj Mahal was designated a UNESCO World Heritage Site in 1983 as "the jewel of Muslim art in India."',
    2),
  (v_quiz_taj_id,
    'Approximately how many artisans built the Taj Mahal?',
    '["5,000", "10,000", "20,000", "50,000"]', 2,
    'Around 20,000 artisans from India, Persia, and Central Asia worked on the Taj Mahal over more than 20 years.',
    3),
  (v_quiz_taj_id,
    'Which city is the Taj Mahal located in?',
    '["Delhi", "Jaipur", "Agra", "Lucknow"]', 2,
    'The Taj Mahal is located in Agra, Uttar Pradesh, on the banks of the Yamuna River.',
    4),
  (v_quiz_taj_id,
    'What type of marble was used to build the Taj Mahal?',
    '["Carrara marble", "Makrana marble", "Rajnagar marble", "Sabar marble"]', 1,
    'Makrana marble from the Makrana quarries in Rajasthan was used, transported by a fleet of 1,000 elephants.',
    5);

  -- HAMPI RUINS
  INSERT INTO public.quiz_questions (quiz_template_id, question, options, correct_answer, explanation, order_index) VALUES
  (v_quiz_hampi_id,
    'Hampi was the capital of which empire?',
    '["Chola Empire", "Maurya Empire", "Vijayanagara Empire", "Hoysala Empire"]', 2,
    'Hampi was the capital of the Vijayanagara Empire, established in 1336 CE.',
    1),
  (v_quiz_hampi_id,
    'The famous stone chariot at Hampi is part of which temple?',
    '["Hazara Rama Temple", "Virupaksha Temple", "Vittala Temple", "Lotus Mahal"]', 2,
    'The stone chariot is part of the Vittala Temple complex, dedicated to Garuda, the divine vehicle of Vishnu.',
    2),
  (v_quiz_hampi_id,
    'In which year was Hampi designated a UNESCO World Heritage Site?',
    '["1982", "1986", "1990", "1994"]', 1,
    'Hampi was designated a UNESCO World Heritage Site in 1986.',
    3),
  (v_quiz_hampi_id,
    'How many musical pillars does the Vittala Temple Ranga Mantapa have?',
    '["36", "48", "56", "64"]', 2,
    'The Ranga Mantapa has 56 slender granite pillars, each producing a different musical note when tapped.',
    4),
  (v_quiz_hampi_id,
    'Which battle led to the fall of the Vijayanagara Empire?',
    '["Battle of Panipat", "Battle of Talikota", "Battle of Plassey", "Battle of Buxar"]', 1,
    'The Battle of Talikota in 1565 led to the fall of the Vijayanagara Empire when Hampi was sacked and burned.',
    5);

  -- BELUR TEMPLE
  INSERT INTO public.quiz_questions (quiz_template_id, question, options, correct_answer, explanation, order_index) VALUES
  (v_quiz_belur_id,
    'Which Hoysala king built the Chennakeshava Temple at Belur?',
    '["Ballala II", "Narasimha I", "Vishnuvardhana", "Vira Ballala"]', 2,
    'King Vishnuvardhana built the temple in 1117 CE to celebrate his victory over the Cholas at the Battle of Talakad.',
    1),
  (v_quiz_belur_id,
    'How many years did it take to complete the Belur Temple?',
    '["50 years", "75 years", "103 years", "150 years"]', 2,
    'The Belur Temple took over 103 years to complete, spanning the reigns of three Hoysala kings.',
    2),
  (v_quiz_belur_id,
    'What are the celestial women bracket carvings on the Belur Temple walls called?',
    '["Apsaras", "Shilabalikas", "Devadasis", "Yakshinis"]', 1,
    'The 42 bracket figures of celestial women are called Shilabalikas, each in a unique graceful pose.',
    3),
  (v_quiz_belur_id,
    'The Belur Temple is dedicated to which deity?',
    '["Shiva", "Brahma", "Vishnu (Chennakeshava)", "Surya"]', 2,
    'The Chennakeshava Temple is dedicated to Vishnu. Chennakeshava means "handsome Keshava," a form of Vishnu.',
    4),
  (v_quiz_belur_id,
    'In which district of Karnataka is Belur located?',
    '["Mysuru district", "Hassan district", "Shivamogga district", "Chikkamagaluru district"]', 1,
    'Belur is located in the Hassan district of Karnataka, near the Hoysala temple town of Halebid.',
    5);

  -- GOLCONDA FORT
  INSERT INTO public.quiz_questions (quiz_template_id, question, options, correct_answer, explanation, order_index) VALUES
  (v_quiz_golconda_id,
    'Which dynasty expanded Golconda into a major fort and capital city?',
    '["Kakatiya dynasty", "Qutb Shahi dynasty", "Nizam of Hyderabad", "Mughal Empire"]', 1,
    'The Qutb Shahi dynasty expanded and strengthened Golconda Fort between the 16th and 17th centuries.',
    1),
  (v_quiz_golconda_id,
    'What is the famous acoustic feature of Golconda Fort?',
    '["A clap at the entrance is heard at the hilltop 1 km away", "Whispers travel through the walls", "Music echoes for 10 seconds", "Sound bounces between twin towers"]', 0,
    'A single clap at the Fateh Darwaza entrance can be heard clearly at the Bala Hissar palace at the summit, nearly 1 km away.',
    2),
  (v_quiz_golconda_id,
    'Which famous diamond originated from the Golconda mines?',
    '["Cullinan Diamond", "Koh-i-Noor Diamond", "Sancy Diamond", "Orlov Diamond"]', 1,
    'The Koh-i-Noor diamond, now in the British Crown Jewels, originated from diamond mines in Golconda''s territory.',
    3),
  (v_quiz_golconda_id,
    'What does "Golconda" mean in Telugu?',
    '["Golden Hill", "Shepherd''s Hill", "Diamond City", "Royal Fort"]', 1,
    'Golconda means "Shepherd''s Hill" in Telugu, referring to the elevated hill on which the fort is built.',
    4),
  (v_quiz_golconda_id,
    'In which year did Aurangzeb capture Golconda Fort after his siege?',
    '["1670", "1687", "1700", "1724"]', 1,
    'Aurangzeb captured Golconda Fort in 1687 after an eight-month siege, ending the Qutb Shahi dynasty.',
    5);

  -- KONARK SUN TEMPLE
  INSERT INTO public.quiz_questions (quiz_template_id, question, options, correct_answer, explanation, order_index) VALUES
  (v_quiz_konark_id,
    'Which king built the Konark Sun Temple?',
    '["Ashoka", "Narasimhadeva I", "Prataparudra", "Anantavarman"]', 1,
    'King Narasimhadeva I of the Eastern Ganga dynasty built the Konark Sun Temple around 1250 CE.',
    1),
  (v_quiz_konark_id,
    'How many wheels does the Konark Sun Temple chariot have?',
    '["12", "18", "24", "36"]', 2,
    'The Konark chariot has 24 wheels (12 pairs), representing the 12 months of the Hindu calendar.',
    2),
  (v_quiz_konark_id,
    'What are the 8 spokes in each wheel of the Konark chariot said to represent?',
    '["8 directions", "8 prahars (3-hour divisions) of the day", "8 planets", "8 Hindu deities"]', 1,
    'The 8 spokes represent the 8 prahars (3-hour time divisions) of the Hindu day, making each wheel a functional sundial.',
    3),
  (v_quiz_konark_id,
    'What do sailors call the Konark Sun Temple?',
    '["White Pagoda", "Black Pagoda", "Sun Chariot", "Surya Mandir"]', 1,
    'Sailors called it the "Black Pagoda" because of its dark silhouette used as a navigation landmark on the Bay of Bengal.',
    4),
  (v_quiz_konark_id,
    'In which year was the Konark Sun Temple designated a UNESCO World Heritage Site?',
    '["1978", "1980", "1984", "1987"]', 2,
    'The Konark Sun Temple was designated a UNESCO World Heritage Site in 1984.',
    5);

  -- QUTUB MINAR
  INSERT INTO public.quiz_questions (quiz_template_id, question, options, correct_answer, explanation, order_index) VALUES
  (v_quiz_qutub_id,
    'What is the height of the Qutub Minar?',
    '["52.5 metres", "62.5 metres", "72.5 metres", "82.5 metres"]', 2,
    'The Qutub Minar stands 72.5 metres tall, making it the world''s tallest brick minaret.',
    1),
  (v_quiz_qutub_id,
    'Who began construction of the Qutub Minar?',
    '["Iltutmish", "Qutb ud-Din Aibak", "Firoz Shah Tughlaq", "Balban"]', 1,
    'Qutb ud-Din Aibak, founder of the Delhi Sultanate, began construction in 1193 CE but only completed the base.',
    2),
  (v_quiz_qutub_id,
    'How many steps are inside the Qutub Minar?',
    '["279", "329", "379", "429"]', 2,
    'The Qutub Minar contains a staircase of 379 steps that spiral up to the top of the tower.',
    3),
  (v_quiz_qutub_id,
    'The Iron Pillar in the Qutb complex was erected during the reign of which king?',
    '["Ashoka", "Samudragupta", "Chandragupta II", "Vikramaditya"]', 2,
    'The Iron Pillar was erected during the reign of Chandragupta II (375–414 CE) and has remained rust-free for 1,600 years.',
    4),
  (v_quiz_qutub_id,
    'Which storey of the Qutub Minar was rebuilt by Firoz Shah Tughlaq after lightning damage?',
    '["Third storey", "Fourth storey", "Fifth storey", "Sixth storey"]', 2,
    'Firoz Shah Tughlaq rebuilt the fifth and final storey in 1368 CE after the original top was destroyed by lightning.',
    5);

  -- ============================================================================
  -- 5. UPDATE STORIES COUNT ON MONUMENTS
  -- ============================================================================
  UPDATE public.monuments SET stories_count = 2 WHERE id IN
    (v_taj_id, v_hampi_id, v_belur_id, v_golconda_id, v_konark_id, v_qutub_id);

  RAISE NOTICE '========================================';
  RAISE NOTICE 'Seed data inserted successfully!';
  RAISE NOTICE '6 Monuments inserted';
  RAISE NOTICE '12 Stories inserted (2 per monument, all approved)';
  RAISE NOTICE '6 Quiz Templates inserted (1 per monument)';
  RAISE NOTICE '30 Quiz Questions inserted (5 per monument)';
  RAISE NOTICE '========================================';
  RAISE NOTICE 'AR Model Mapping:';
  RAISE NOTICE '  Taj Mahal          → 3d_taj_mahal.glb';
  RAISE NOTICE '  Hampi Ruins        → Hampi Chariot.glb';
  RAISE NOTICE '  Belur Temple       → belur.glb';
  RAISE NOTICE '  Golconda Fort      → create_golconda_fort.glb';
  RAISE NOTICE '  Konark Sun Temple  → konark.glb';
  RAISE NOTICE '  Qutub Minar        → qutubminar.glb';
  RAISE NOTICE '========================================';

END $$;
