#!/usr/bin/env ruby
# frozen_string_literal: true

# Profile generation script for lingua-ruby
# Usage: ruby script/generate_profiles.rb
#
# Generates n-gram frequency profiles for language detection.
# Each profile is a JSON file mapping n-grams to their frequency rank.

require "json"

PROFILES_DIR = File.join(__dir__, "..", "lib", "lingua_ruby", "profiles")

# Representative text samples for each language
SAMPLES = {
  # European languages (25)
  en: "The quick brown fox jumps over the lazy dog. This is a test of the English language detection system. The United Kingdom and the United States are both English-speaking countries with rich histories and diverse cultures spanning many centuries of development and growth.",
  fr: "La France est un pays situé en Europe occidentale. La langue française est parlée dans de nombreux pays du monde. Paris est la capitale de la France et est connue pour sa culture, sa gastronomie et ses monuments historiques comme la Tour Eiffel.",
  de: "Deutschland ist ein Land in Mitteleuropa. Die deutsche Sprache wird von vielen Menschen gesprochen. Berlin ist die Hauptstadt Deutschlands und ist bekannt für seine Geschichte, Kultur und Architektur. Die Bundesrepublik Deutschland ist ein föderaler Staat.",
  es: "España es un país situado en el suroeste de Europa. El español es una de las lenguas más habladas del mundo. Madrid es la capital de España y es conocida por su rica cultura, historia y gastronomía tradicional que atrae a millones de visitantes cada año.",
  pt: "Portugal é um país situado no sudoeste da Europa. A língua portuguesa é falada em muitos países do mundo. Lisboa é a capital de Portugal e é conhecida pela sua cultura, história e gastronomia. O Brasil também fala português como língua oficial.",
  it: "L'Italia è un paese situato nel sud dell'Europa. La lingua italiana è conosciuta per la sua bellezza e musicalità. Roma è la capitale dell'Italia ed è famosa per la sua storia antica, l'arte rinascimentale e la cucina deliziosa che attira milioni di turisti.",
  nl: "Nederland is een land in West-Europa. De Nederlandse taal wordt gesproken in Nederland en België. Amsterdam is de hoofdstad van Nederland en is bekend om zijn grachten, musea en culturele diversiteit. Het land staat ook bekend om zijn windmolens en tulpen.",
  ru: "Россия является крупнейшей страной мира по территории. Русский язык является одним из самых распространённых языков в мире. Москва является столицей России и крупнейшим городом страны с богатой историей и культурой.",
  pl: "Polska jest krajem położonym w Europie Środkowej. Język polski jest jednym z języków słowiańskich. Warszawa jest stolicą Polski i największym miastem w kraju. Polska ma bogatą historię i kulturę, która przyciąga wielu turystów z całego świata.",
  sv: "Sverige är ett land i norra Europa. Det svenska språket talas av cirka tio miljoner människor. Stockholm är Sveriges huvudstad och är känt för sin vackra arkitektur, kultur och historia. Sverige är också känt för sin natur och sina innovationer.",
  da: "Danmark er et land i Nordeuropa. Det danske sprog tales af cirka seks millioner mennesker. København er Danmarks hovedstad og er kendt for sin arkitektur, kultur og historie. Danmark er også kendt for sit velfærdssystem og sin livskvalitet.",
  no: "Norge er et land i Nord-Europa. Det norske språket tales av omtrent fem millioner mennesker. Oslo er Norges hovedstad og er kjent for sin vakre natur, kultur og historie. Norge er også kjent for sine fjorder og sin oljeindustri.",
  fi: "Suomi on maa Pohjois-Euroopassa. Suomen kieltä puhuu noin viisi miljoonaa ihmistä. Helsinki on Suomen pääkaupunki ja tunnetaan kauniista arkkitehtuuristaan, kulttuuristaan ja historiastaan. Suomi tunnetaan myös saunastaan ja luonnostaan.",
  tr: "Türkiye Avrupa ve Asya kıtalarında yer alan bir ülkedir. Türk dili dünyada yaklaşık seksen milyon kişi tarafından konuşulmaktadır. Ankara Türkiye'nin başkentidir ve İstanbul en büyük şehridir. Türkiye zengin bir tarihe ve kültüre sahiptir.",
  cs: "Česká republika je stát ve střední Evropě. Český jazyk je jedním ze slovanských jazyků. Praha je hlavní město České republiky a je známá svou krásnou architekturou, historií a kulturou. Česko je také známé svým pivem a tradicemi.",
  ro: "România este o țară situată în sud-estul Europei. Limba română este una dintre limbile romanice. București este capitala României și cel mai mare oraș din țară. România are o istorie bogată și o cultură diversă care atrage mulți turiști.",
  hu: "Magyarország egy közép-európai ország. A magyar nyelv egy finnugor nyelv, amely egyedülálló Európában. Budapest Magyarország fővárosa és legnagyobb városa. Az ország gazdag történelemmel és kultúrával rendelkezik, amely vonzza a turistákat.",
  el: "Η Ελλάδα είναι μια χώρα στη νοτιοανατολική Ευρώπη. Η ελληνική γλώσσα έχει μια πολύ μακρά ιστορία και είναι μία από τις αρχαιότερες γλώσσες του κόσμου. Η Αθήνα είναι η πρωτεύουσα της Ελλάδας και είναι γνωστή για τον Παρθενώνα.",
  bg: "България е страна в Югоизточна Европа. Българският език е южнославянски език. София е столицата на България и най-големият град в страната. България има богата история и култура, която привлича много туристи от цял свят.",
  hr: "Hrvatska je država u jugoistočnoj Europi. Hrvatski jezik je jedan od slavenskih jezika. Zagreb je glavni grad Hrvatske i najveći grad u zemlji. Hrvatska je poznata po svojoj lijepoj obali, kulturnoj baštini i turističkim destinacijama.",
  sk: "Slovensko je krajina v strednej Európe. Slovenský jazyk je jedným zo slovanských jazykov. Bratislava je hlavné mesto Slovenska a najväčšie mesto v krajine. Slovensko má bohatú históriu a kultúru, ktorá priťahuje mnohých turistov.",
  uk: "Україна є країною у Східній Європі. Українська мова є однією зі слов'янських мов. Київ є столицею України та найбільшим містом країни. Україна має багату історію та культуру, яка приваблює багатьох туристів з усього світу.",
  lt: "Lietuva yra šalis Šiaurės Europoje. Lietuvių kalba yra viena iš seniausių gyvų kalbų pasaulyje. Vilnius yra Lietuvos sostinė ir didžiausias miestas šalyje. Lietuva turi turtingą istoriją ir kultūrą, kuri traukia daug turistų.",
  lv: "Latvija ir valsts Ziemeļeiropā. Latviešu valoda ir viena no baltu valodām. Rīga ir Latvijas galvaspilsēta un lielākā pilsēta valstī. Latvija ir pazīstama ar savu bagāto vēsturi, kultūru un skaisto dabu, kas piesaista daudzus tūristus.",
  et: "Eesti on riik Põhja-Euroopas. Eesti keel on soome-ugri keelkonda kuuluv keel. Tallinn on Eesti pealinn ja suurim linn riigis. Eesti on tuntud oma rikkaliku ajaloo, kultuuri ja kauni looduse poolest, mis meelitab paljusid turiste.",

  # Asian languages (10) — some already exist: ja, ko, zh, ar
  th: "ประเทศไทยเป็นประเทศที่ตั้งอยู่ในเอเชียตะวันออกเฉียงใต้ ภาษาไทยเป็นภาษาราชการของประเทศไทย กรุงเทพมหานครเป็นเมืองหลวงของประเทศไทยและเป็นเมืองที่ใหญ่ที่สุดในประเทศ",
  vi: "Việt Nam là một quốc gia nằm ở Đông Nam Á. Tiếng Việt là ngôn ngữ chính thức của Việt Nam. Hà Nội là thủ đô của Việt Nam và là thành phố lớn thứ hai sau Thành phố Hồ Chí Minh. Việt Nam có lịch sử và văn hóa phong phú.",
  tl: "Ang Pilipinas ay isang bansang matatagpuan sa Timog-silangang Asya. Ang wikang Filipino ay ang pambansang wika ng Pilipinas. Ang Maynila ay ang kabisera ng Pilipinas at isa sa mga pinakamalaking lungsod sa bansa.",
  hi: "भारत दक्षिण एशिया में स्थित एक देश है। हिंदी भाषा भारत की राजभाषा है और दुनिया में सबसे अधिक बोली जाने वाली भाषाओं में से एक है। नई दिल्ली भारत की राजधानी है और एक प्रमुख शहर है।",
  bn: "বাংলাদেশ দক্ষিণ এশিয়ার একটি দেশ। বাংলা ভাষা বাংলাদেশের রাষ্ট্রভাষা এবং পৃথিবীর অন্যতম প্রধান ভাষা। ঢাকা বাংলাদেশের রাজধানী এবং দেশের বৃহত্তম শহর।",
  ta: "இந்தியா தெற்காசியாவில் உள்ள ஒரு நாடு. தமிழ் மொழி உலகின் பழமையான மொழிகளில் ஒன்றாகும். சென்னை தமிழ்நாட்டின் தலைநகரம் மற்றும் இந்தியாவின் முக்கிய நகரங்களில் ஒன்றாகும்.",
  te: "భారతదేశం దక్షిణాసియాలో ఉన్న ఒక దేశం. తెలుగు భాషను ఆంధ్రప్రదేశ్ మరియు తెలంగాణ రాష్ట్రాల్లో మాట్లాడతారు. హైదరాబాద్ తెలంగాణ రాజధాని మరియు ఒక ప్రముఖ నగరం.",
  ur: "پاکستان جنوبی ایشیا میں واقع ایک ملک ہے۔ اردو زبان پاکستان کی قومی زبان ہے اور دنیا کی سب سے زیادہ بولی جانے والی زبانوں میں سے ایک ہے۔ اسلام آباد پاکستان کا دارالحکومت ہے۔",
  fa: "ایران کشوری در غرب آسیا است. زبان فارسی یکی از قدیمی‌ترین زبان‌های جهان است و در ایران، افغانستان و تاجیکستان صحبت می‌شود. تهران پایتخت ایران و بزرگ‌ترین شهر این کشور است.",
  my: "မြန်မာနိုင်ငံသည် အရှေ့တောင်အာရှတွင် တည်ရှိသော နိုင်ငံတစ်ခုဖြစ်သည်။ မြန်မာဘာသာသည် မြန်မာနိုင်ငံ၏ ရုံးသုံးဘာသာစကားဖြစ်သည်။ နေပြည်တော်သည် မြန်မာနိုင်ငံ၏ မြို့တော်ဖြစ်သည်။",

  # African languages (5)
  sw: "Tanzania ni nchi iliyoko Afrika Mashariki. Lugha ya Kiswahili ni lugha rasmi ya Tanzania na Kenya. Dodoma ni mji mkuu wa Tanzania lakini Dar es Salaam ndio mji mkubwa zaidi. Kiswahili kinazungumzwa na mamilioni ya watu Afrika Mashariki.",
  ha: "Najeriya kasa ce da ke yammacin Afirka. Harshen Hausa na daga cikin manyan harsunan Afirka kuma ana magana da shi a kasashen yammacin Afirka da dama. Abuja ita ce babban birnin Najeriya kuma Lagos ita ce birni mafi girma.",
  yo: "Nàìjíríà jẹ́ orílẹ̀ èdè kan ní ìwọ̀ oòrùn Áfíríkà. Èdè Yorùbá jẹ́ ọ̀kan lára àwọn èdè tí wọ́n ń sọ ní Nàìjíríà. Èdè Yorùbá ni ọ̀pọ̀lọpọ̀ ènìyàn ń sọ ní ìwọ̀ oòrùn gúúsù Nàìjíríà àti àwọn orílẹ̀ èdè míràn.",
  am: "ኢትዮጵያ በምስራቅ አፍሪካ የምትገኝ ሀገር ናት። አማርኛ ቋንቋ የኢትዮጵያ ብሔራዊ ቋንቋ ነው። አዲስ አበባ የኢትዮጵያ ዋና ከተማ ናት። ኢትዮጵያ ረጅም ታሪክ ያላት ሀገር ናት።",
  zu: "INingizimu Afrika iyizwe eliseningizimu ye-Afrika. IsiZulu silulimi olukhuluma ngabantu abaningi eNingizimu Afrika. IPretoria iyinhloko-dolobha yaseNingizimu Afrika. IsiZulu singolunye lwezilimi ezisemthethweni eNingizimu Afrika."
}

def generate_profile(text, range: 1..3, max_size: 300)
  normalized = text.downcase
    .gsub(/[0-9]/, "")
    .gsub(/[\p{P}\p{S}]/, " ")
    .gsub(/\s+/, " ")
    .strip

  ngrams = Hash.new(0)
  range.each do |n|
    chars = normalized.chars
    (0..chars.length - n).each do |i|
      gram = chars[i, n].join
      ngrams[gram] += 1 unless gram.strip.empty?
    end
  end

  sorted = ngrams.sort_by { |_, count| -count }
  sorted.first(max_size).each_with_index.map { |(gram, _), idx| [gram, idx] }.to_h
end

# Generate profiles
FileUtils.mkdir_p(PROFILES_DIR) unless Dir.exist?(PROFILES_DIR)

SAMPLES.each do |lang, text|
  profile = generate_profile(text)
  path = File.join(PROFILES_DIR, "#{lang}.json")

  # Don't overwrite existing profiles that may be better quality
  if File.exist?(path)
    puts "  SKIP #{lang} (already exists)"
    next
  end

  File.write(path, JSON.pretty_generate(profile))
  puts "  GENERATED #{lang} (#{profile.size} ngrams)"
end

puts "\nDone! #{Dir.glob(File.join(PROFILES_DIR, '*.json')).size} total profiles."
