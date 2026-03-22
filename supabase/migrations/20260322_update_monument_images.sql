-- ============================================================================
-- Update Monument Image URLs
-- Uses Wikipedia Commons images (public domain / CC licensed)
-- Run this AFTER the seed data script
-- ============================================================================

UPDATE public.monuments
SET image_url = 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/1d/Taj_Mahal_%28Edited%29.jpeg/1280px-Taj_Mahal_%28Edited%29.jpeg'
WHERE title = 'Taj Mahal';

UPDATE public.monuments
SET image_url = 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/10/Stone_Chariot_Hampi.JPG/1280px-Stone_Chariot_Hampi.JPG'
WHERE title = 'Hampi Ruins';

UPDATE public.monuments
SET image_url = 'https://upload.wikimedia.org/wikipedia/commons/thumb/3/3c/Chennakeshava_temple_Belur.jpg/1280px-Chennakeshava_temple_Belur.jpg'
WHERE title = 'Belur Temple';

UPDATE public.monuments
SET image_url = 'https://upload.wikimedia.org/wikipedia/commons/thumb/8/84/Golconda_Hyderabad_India.jpg/1280px-Golconda_Hyderabad_India.jpg'
WHERE title = 'Golconda Fort';

UPDATE public.monuments
SET image_url = 'https://upload.wikimedia.org/wikipedia/commons/thumb/6/6a/Konarka_temple.jpg/1280px-Konarka_temple.jpg'
WHERE title = 'Konark Sun Temple';

UPDATE public.monuments
SET image_url = 'https://upload.wikimedia.org/wikipedia/commons/thumb/e/ef/Qutb_Minar_mbt.jpg/800px-Qutb_Minar_mbt.jpg'
WHERE title = 'Qutub Minar';

-- Verify
SELECT title, image_url FROM public.monuments ORDER BY title;
