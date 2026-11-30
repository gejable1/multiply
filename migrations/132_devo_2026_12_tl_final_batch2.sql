-- migrations/132_devo_2026_12_tl_final_batch2.sql
-- S116 - December 2026 Tagalog, second reviewer's FINAL text for 11 days, published.
--   Dec 9-12, 14-15, 23-25, 28, 31.
--   Source: second reviewer's RCC_Devotional_Guide_2026-12_Daniel_TAGALOG_DRAFT.docx (Nov 30, evening).
--   Only Tagalog parts (title, story, explanation, response, prayer, weekly summary); Bible text untouched.
--   Spacing around commas tidied (e.g. "naman ," -> "naman,"). Nothing else changed.
--   HELD as draft for the Pastor's call (wording questions): Dec 8, 26, 29, 30.
--   Days the Pastor already marked 'reviewed' are left as they are.
-- NEEDS 129 + 130. RUN FLAT (no BEGIN/COMMIT). Idempotent.

UPDATE public.devotionals d
   SET title_tl = v.title_tl, story_tl = v.story_tl, explanation_tl = v.explanation_tl,
       response_tl = v.response_tl, prayer_tl = v.prayer_tl,
       weekly_summary_tl = COALESCE(v.weekly_summary_tl, d.weekly_summary_tl),
       tl_status = 'reviewed', updated_at = now()
  FROM (VALUES
  (DATE '2026-12-09', $q$Kapag Lahat ay Yumuyukod$q$, $q$Dalawang taon nang kusinero si Joshua sa isang cargo ship nang magsimula ang bagong kaayusan.

Sa isang daungan sa ibang bansa, nagsimulang bumili ang ilan sa mga crew ng mga karton ng murang sigarilyo at itinatago ang mga ito sa mga bodega ng barko. Sa susunod na daungan, ibinebenta nila ang mga ito sa isang kontak sa pier nang hindi nagbabayad ng buwis. Malaki ang tubo. "Ginagawa 'yan ng lahat sa rutang ito," paliwanag ng chief steward na si Herminio. "Small thing lang. Hindi malalaman ng kompanya."

Ang bodega ni Joshua ang pinakamagandang taguan sa buong barko. Hiniling ni Herminio na ilipat niya ang ilang sako ng bigas para magkaroon ng puwang.

Naisip ni Joshua ang kanyang asawa at dalawang anak sa bahay. Naisip niya ang dagdag na pera. Naisip din niya kung anong klaseng lalaki ang gusto niyang makita ng mga anak niya pag-uwi niya.

"Sorry, Chief," tahimik niyang sabi. "Hindi ko kaya. Magluluto ako para sa lahat, maglilinis ako, kukuha ako ng dagdag na shift. Pero hindi ako makatutulong dito."

Noong una, walang nagsalita. Pagkatapos, nagsimula ang mga pagbabago. Bigla na lang naging "masyadong maalat" ang luto niya. May nagtago ng tsinelas niya. Sa oras ng kainan, hindi na tumatabi sa mesa niya ang mga lalaki.

Makalipas ang dalawang linggo, ipinatawag ng kapitan si Joshua sa kanyang opisina. "Sinasabi ng ilang crew na hindi ka raw team player," sabi niya habang nakatingin sa isang papel. "Mahirap ka raw pakisamahan."

Kumakabog ang dibdib ni Joshua. Alam niya kung sino ang nagreklamo at kung bakit. Huminga siya nang malalim.

"Kapitan, ginawa ko po ang bawat gawaing ibinigay sa akin. Puwede n'yo pong tingnan ang logbook. Iisang bagay lang po ang tinanggihan ko." Huminto siya sandali. "Kung gusto n'yo pong malaman kung ano iyon, tingnan n'yo po ang bodega malapit sa galley."

Matagal siyang tinitigan ng kapitan. Pagkatapos, dinampot nito ang telepono. Hindi alam ni Joshua kung ano ang matutuklasan ng kapitan, o kung gagawing miserable ng crew ang natitirang biyahe. Naghugas siya ng kamay, isinuot ang kanyang apron, at inisip ang kanyang asawa at mga anak na naghihintay sa bahay. Anuman ang mangyari, hindi siya yumukod.$q$, $q$Nakita ni Nebuchadnezzar sa panaginip ang isang rebultong may gintong ulo. Ngayon, nagtayo siya ng rebultong ginto mula ulo hanggang paa, mga siyamnapung talampakan ang taas. Para bang sinasabi niya, "Hindi lilipas ang aking kaharian." Ipinatawag niya ang bawat opisyal sa imperyo sa kapatagan ng Dura para yumukod sa harap nito.

Pansinin ang mahahabang listahan sa kabanatang ito: mga opisyal, instrumentong pangmusika, mga bansa, at mga wika. Inuulit-ulit ang mga ito. Ipinipinta ng manunulat ang larawan ng napakabigat na panggigipit. Naroon ang lahat ng mahahalagang tao. Tumutugtog ang musika. Sabay-sabay na nagpapatirapa ang buong madla. At para sa sinumang tumanggi, may naglalagablab na pugon na naghihintay.

Higit pa ito sa pulitika. Ang pagyukod sa rebulto ay nangangahulugan ng pagpaparangal sa mga diyos ng hari at pagbibigay sa kanya ng pinakamataas na katapatan. Para sa bayan ng Diyos, idolatriya ito, tuwirang paglabag sa unang dalawang utos.

Pagkatapos, may ilang astrologong "may masamang hangaring nagsumbong laban sa mga Judio" (t. 8). Malamang ay mga lalaki ito na naiinggit at nagagalit sa tagumpay nina Shadrach, Meshach, at Abednego. Ginamit nila ang utos ng hari bilang sandata. Ang katapatan sa Diyos ay minsang nagpapagalit sa mga tao, hindi dahil may ginawa tayong mali, kundi dahil ang pagtanggi nating yumukod ay naglalantad sa ginagawa ng lahat.

Bihira nang may kinalaman sa mga gintong rebulto ang idolatriya ngayon. Pero pareho pa rin ang panggigipit. Kapag "tumugtog ang musika" sa trabaho, sa paaralan, o online, inaasahang yuyukod ang lahat sa pera, kasikatan, kaginhawahan, o sa "ginagawa naman ng lahat." Hindi kailanman madali ang tumayo habang yumuyukod ang lahat. Pero ganito ipinapakita ng bayan ng Diyos sa mundo kung sino ang tunay nilang Hari.$q$, $q$Itinuturo sa akin ng talatang ito na darating ang mga sandaling yuyukod ang lahat ng nasa paligid ko, at kailangan kong magpasya kung tatayo ako. Napaliligiran sina Shadrach, Meshach, at Abednego ng mga opisyal, musika, at banta ng pugon. Pero hindi nila ibinigay ang kanilang pagsamba kaninuman maliban sa Diyos.

Inaamin ko na minsan ay yumuyukod ako para lang hindi mapansin. Sumasabay ako sa tsismis, sa maliliit na pandaraya, o sa mga gawing alam kong hindi nakalulugod sa Diyos, dahil lang ginagawa ito ng lahat. Dapat kong hilingin sa Panginoon na ipakita sa akin ang mga "gintong rebulto" sa buhay ko: anumang bagay na pinararangalan ko nang higit sa Kanya o niyuyukuran ko dahil sa takot.

Pinaaalala rin sa akin na ang katapatan ay maaaring magdala ng paratang. Maaaring hindi ako maunawaan ng mga tao o magsalita pa sila laban sa akin. Dahil alam kong hinarap ng tatlong binata ang mga nagsumbong nang may masamang hangarin, hindi na ako magugulat kapag may kapalit ang paggawa ng tama.

Dahil sa kanilang halimbawa, sisikapin kong manindigan nang may kababaang-loob at paggalang. Hindi ko kailangang maging mayabang o maingay. Kailangan ko lang manatiling nakatayo kapag tumugtog ang musika.

Ngayong linggo, papangalanan ko ang isang bahagi ng buhay ko kung saan ako yumuyukod sa panggigipit, at hihingi ako sa Diyos ng tapang na tumayo.$q$, $q$Panginoon, Kayo lamang po ang karapat-dapat sa aking pagsamba. Patawarin po Ninyo ako sa mga pagkakataong yumukod ako sa panggigipit, sa takot, o sa karamihan sa halip na parangalan Kayo. Ipakita po Ninyo ang mga diyos-diyosan sa puso ko na hindi ko napapansin. Bigyan po Ninyo ako ng tapang na tumayo kapag yumuyukod ang lahat, at ng kababaang-loob na gawin ito nang walang kayabangan. Kapag hindi ako nauunawaan o pinararatangan dahil sa paggawa ng tama, tulungan po Ninyo akong magtiwala na ipagtatanggol N'yo ako. Nawa'y ipakita ng buhay ko sa mundo kung sino ang tunay kong Hari. Sa pangalan ni Jesus, amen.$q$, NULL),
  (DATE '2026-12-10', $q$Kahit Hindi$q$, $q$Labing-isang taon nang nagmamaneho ng trak si Melchor para sa iisang trading company. Naghahakot siya ng mga sako ng feeds at pataba mula sa pier papunta sa mga bodega sa probinsya. Maingat siya, hindi kailanman nahuhuli, at hindi pa kailanman naaksidente.

Isang umaga, ipinatawag siya ng operations manager na si Mr. Salcedo sa opisina. "May malaking shipment tayo ngayon. Magkarga ka ng sampung toneladang higit sa karaniwan."

Napakunot ang noo ni Melchor. "Sir, sobra-sobra na po 'yan sa limit. Hindi kakayanin ng preno ang daan sa bundok."

Iniusog ni Mr. Salcedo ang isang papel sa mesa. Isa itong weighbridge ticket, napunan na ng mas mababang timbang. "Huwag kang mag-alala. May kontak ako sa timbangan. Magmaneho ka lang."

Matagal na tinitigan ni Melchor ang pekeng ticket. Naisip niya ang tatlo niyang anak na nag-aaral at ang motorsiklong hinuhulugan pa niya. Naisip din niya ang mga jeepney at tricycle na nadaraanan niya araw-araw sa daang iyon sa bundok, punô ng mga pamilya.

"Sir," sabi niya, "hindi ko po kaya."

Tumigas ang mukha ni Mr. Salcedo. "Alam mo namang may sampung drayber na naghihintay sa trabaho mo."

"Alam ko po, sir." Nanginginig ang boses ni Melchor, pero nagpatuloy siya. "Baka tanggalin n'yo ako. Baka bigyan ako ng Diyos ng ibang trabaho, baka hindi. Pero hindi ako magmamaneho ng overloaded na trak pababa ng bundok na iyon. Kahit mawalan ako ng trabahong ito, hindi ko gagawin."

Tinanggal siya makalipas ang dalawang linggo.

Nang gabing iyon, umupo siya kasama ang asawa niyang si Veronica sa kanilang maliit na mesa sa kusina. Inaasahan niyang magagalit ito. Sa halip, hinawakan nito ang kanyang kamay.

"Pinakasalan ko ang lalaking hindi isusugal ang buhay ng ibang tao para sa pera," sabi niya. "Siya pa rin ang asawa ko."

Apat na buwang nag-sideline si Melchor sa kung anu-anong trabaho. Hindi ito naging madali. Pero mahimbing ang tulog niya gabi-gabi, at hindi niya kailanman pinagsisihan ang umagang iyon.$q$, $q$Si Nebuchadnezzar, "punô ng matinding galit," ay nagbigay pa ng isang pagkakataon sa tatlong binata. Tutugtog ulit ang musika. Kung yuyukod sila, patatawarin sila. Kung hindi naman, naghihintay sa kanila ang pugon. Pagkatapos ay nagdagdag siya ng hamon: "Sinong diyos ang makapagliligtas sa inyo mula sa aking mga kamay?" (t. 15).

Ang sagot nila ay isa sa pinakamatapang na pahayag sa Bibliya. "Hindi na namin kailangang sagutin kayo sa bagay na ito" (t. 16). Hindi sila bastos. Hindi lang nila kailangan ng panahon para pag-isipan pa. Matagal nang naayos ang tanong na iyon.

Sa talata 17, ganito ang mababasa sa BSB: "Kung ang Diyos na aming pinaglilingkuran ay umiiral." Hindi ito pag-aalinlangan. Paraan ito ng pagsagot sa pangungutyang tanong ng hari. Para bang sinasabi nila, "Tinatanong mo kung sinong diyos ang makapagliligtas sa amin? Kung umabot man sa pugon, totoo ang aming Diyos, at kaya Niya."

Pagkatapos ay ang mga salitang nagpalakas sa mga mananampalataya sa loob ng maraming siglo: "Ngunit kahit hindi Niya gawin... hindi kami maglilingkod sa inyong mga diyos" (t. 18).

Ito ang hinog na pananampalataya. Tiyak sila sa kapangyarihan ng Diyos, pero hindi nila inakalang alam nila ang plano ng Diyos. Nagtiwala sila na kaya Niya silang iligtas, at susundin nila Siya kahit piliin Niyang hindi gawin iyon.

Akala ng ilan, ang pananampalataya ay laging pag-asa sa resultang gusto natin. Pero ang tunay na pananampalataya ay nakasandig sa kung sino ang Diyos, hindi sa kung ano ang gagawin Niya para sa atin. Ang ating pagsunod ay hindi kasunduan sa Diyos. Sumusunod tayo dahil karapat-dapat Siya, dumating man ang apoy o hindi.

Kaya mo bang sabihin sa Diyos ngayon ang "kahit hindi"?$q$, $q$Itinuturo sa akin ng talatang ito ang pagkakaiba ng pananampalataya sa Diyos at pananampalataya sa resultang gusto ko. Naniwala sina Shadrach, Meshach, at Abednego na kaya silang iligtas ng Diyos, pero handa silang sumunod sa Kanya kahit hindi Niya iyon gawin. Inaamin ko na madalas ay may kondisyon ang pananampalataya ko. Nagtitiwala ako sa Diyos hangga't nasusunod ang gusto ko, at nahihirapan ako kapag hindi.

Dapat kong hilingin sa Panginoon na bigyan ako ng pananampalatayang "kahit hindi." Kahit hindi agad dumating ang paggaling, magtitiwala ako sa Kanya. Kahit mawala sa akin ang trabaho, ang pagkakataon, o ang pagsang-ayon ng mga tao, mananatili akong tapat. Kahit hindi masagot ang mga panalangin ko sa paraang inaasahan ko, hindi ako tatalikod.

Hinahamon din ako ng katatagan nila. Hindi na nila kinailangang makipagtalo sa hari. Dahil alam kong ang pag-aatubili ay madalas humahantong sa pakikipagkompromiso, sisikapin kong ayusin nang maaga ang aking mga paninindigan, para kapag dumating ang panggigipit, malinaw na ang sagot ko.

Dahil karapat-dapat ang Diyos sa aking pagsunod anuman ang mangyari, pipiliin kong parangalan Siya ngayon sa isang desisyong maaaring may kapalit ang pagsunod sa Kanya.$q$, $q$Makapangyarihang Diyos, naniniwala po ako na kaya N'yong gawin nang higit pa sa hinihingi o iniisip ko. Pero kahit hindi N'yo gawin ang gusto ko, pinipili ko pong magtiwala at sumunod sa Inyo. Patawarin po Ninyo ako sa mga pagkakataong naging tawaran ang pananampalataya ko sa halip na pagsuko. Bigyan po Ninyo ako ng matatag na pusong hindi natitinag kapag dumarating ang panggigipit. Tulungan po Ninyo akong parangalan Kayo, iligtas man ako mula sa apoy o kailangan kong lumakad sa gitna nito. Karapat-dapat po Kayo sa aking pagsamba sa bawat panahon. Sa pangalan ni Jesus, amen.$q$, NULL),
  (DATE '2026-12-11', $q$May Iba Pang Kasama sa Apoy$q$, $q$Nang mamatay ang asawa niyang si Eduardo, tumigil na si Lourdes sa pagsagot sa kanyang telepono.

Tatlumpung taon siyang nanahi ng mga uniporme sa paaralan at mga gown sa harapang silid ng kanilang maliit na bahay, habang nag-aayos naman ng relo si Eduardo sa mesang katabi niya. Ngayon, bakante na ang mesa nito, maayos pa ring nakasalansan ang mga gamit niya sa isang lumang lata. Ilang oras na nakaupo si Lourdes sa kanyang makinang panahi nang hindi man lang ito binubuksan.

Malayo ang tirahan ng kanyang mga anak at hanggang tawag lang ang kaya nila. Nagpapadala ng mensahe ang mga kaibigan: "Sabihan mo lang ako kung may kailangan ka." Hindi kailanman nagsabi si Lourdes kaninuman.

Maliban na lang kay Carmela, na hindi nagtanong. Dumating na lang si Carmela.

Tatlong bahay lang ang layo ni Carmela. Biyuda rin siya, isang retiradong labandera na masakit ang tuhod at malakas tumawa. Sa unang umaga, kumatok siya, pumasok nang hindi na naghihintay, at naglapag ng dalawang tasa ng mainit na salabat. Hindi siya gaanong nagsalita. Umupo lang siya.

Kinabukasan, dumating ulit siya. At sa sumunod na araw. May mga araw na nagwawalis siya ng sahig. May mga araw na nagdadala siya ng kanin at pritong isda. May mga gabing hindi mapigilan ni Lourdes ang pag-iyak, at hinahawakan lang ni Carmela ang kanyang kamay hanggang makatulog siya sa sofa, saka ito tahimik na lalabas.

Lumipas ang mga buwan. Isang hapon, binuksan ulit ni Lourdes ang kanyang makinang panahi. Narinig ni Carmela ang pamilyar na ugong mula sa kalye at paika-ikang lumapit nang nakangiti.

Gumagawa si Lourdes ng isang damit. Asul ito, ang paboritong kulay ni Carmela.

"Bakit mo ginagawa 'yan?" tanong ni Carmela habang hinahaplos ang tela.

Huminto si Lourdes at tiningnan ang kaibigan. "Dahil dapat sana'y tinupok na ako ng pinakamasamang taon ng buhay ko," mahina niyang sabi. "Pero hindi ako nag-iisa roon. Nandoon ka sa buong panahong iyon."

Malakas na tumawa si Carmela at pinunasan ang kanyang mga mata. "Siyempre naman. Saan pa ba ako pupunta?"$q$, $q$Umapaw ang galit ng hari. Iniutos niyang painitin ang pugon nang pitong beses na higit sa karaniwan, sobrang init na namatay sa apoy ang mga sundalong naghagis sa tatlong binata. Bumagsak sa apoy sina Shadrach, Meshach, at Abednego, nakagapos at may buong kasuotan.

Pagkatapos ay napatayo ang hari sa pagkagulat. "Hindi ba't tatlong lalaki ang inihagis natin sa apoy, mahigpit na nakagapos?... Tingnan ninyo! Apat na lalaki ang nakikita ko, walang gapos at walang pinsala, naglalakad sa gitna ng apoy, at ang ikaapat ay mukhang anak ng mga diyos!" (t. 24–25).

Pansinin ang tatlong bagay. Una, hindi sila inilayo ng Diyos sa apoy. Sinalubong Niya sila sa loob nito. Ikalawa, ang tanging tinupok ng apoy ay ang mga lubid na nakagapos sa kanila. Ikatlo, hindi sila nag-iisa. May ikaapat na anyong naglalakad kasama nila. Tinawag siya kalaunan ni Nebuchadnezzar na isang anghel. Maraming Cristiano ang nakakita sa kanya ng larawan ng Anak ng Diyos, na nangangakong makakasama ng Kanyang bayan sa bawat pagsubok.

Nang lumabas sila, "kahit isang buhok sa kanilang ulo ay hindi nasunog... at wala silang amoy ng apoy" (t. 27). Buo ang pagliligtas ng Diyos.

Ang haring nagtanong noon, "Sinong diyos ang makapagliligtas sa inyo?" ay sumagot na ngayon sa sarili niyang tanong: "Walang ibang diyos na makapagliligtas nang ganito" (t. 29). Ang kanilang katapatan ay naging patotoo sa buong imperyo.

Hindi ipinangako ng Diyos na ilalayo Niya tayo sa bawat apoy. Pero ipinangako Niya, "Kapag lumakad ka sa apoy, hindi ka masusunog" (Isaias 43:2). Sa pinakamabigat mong pagsubok, hindi ka kailanman nag-iisa. May iba pang kasama mo sa apoy.$q$, $q$Itinuturo sa akin ng talatang ito na mas dakila ang presensya ng Diyos kaysa sa anumang apoy na haharapin ko. Hindi Niya pinigilan na maihagis ang tatlong binata sa pugon, pero lumakad Siya kasama nila sa loob nito. Inaamin ko na madalas ay pagtakas lang sa mga pagsubok ang ipinapanalangin ko. Gusto kong ilayo ng Diyos ang apoy. Pero ipinapakita sa akin ng Daniel 3 na minsan, ang mas dakila Niyang regalo ay ang Kanyang presensya sa gitna ng apoy.

Naaaliw ako na ang tanging tinupok ng apoy ay ang mga lubid. Dahil alam kong kayang gamitin ng Diyos ang pinakamahihirap kong panahon para palayain ako sa mga bagay na gumagapos sa akin, tulad ng takot, kayabangan, o pagkakapit sa mga bagay ng mundo, dapat ko nang itigil ang pagturing sa bawat pagsubok bilang kawalan.

Sisikapin kong alalahanin, kapag nasa gitna ako ng masakit na panahon, na hindi ako nag-iisa. Kasama ko si Jesus, at itatawid Niya ako.

Hinahamon din akong maging tulad ng ikaapat na lalaki sa apoy ng ibang tao. May mga tao sa paligid ko na dumaraan sa pagdadalamhati, sakit, o kawalan. Dahil kasama ko ang Diyos, pipiliin kong samahan ang isang taong nasasaktan ngayong linggo, hindi para magbigay ng payo, kundi para lang naroon ako.$q$, $q$Panginoong Jesus, salamat po sa paglakad Ninyo kasama ko sa gitna ng apoy. Kapag humaharap ako sa mga pagsubok na hindi ko matakasan, ipaalala po Ninyo na nasa tabi ko lang Kayo. Gamitin po Ninyo ang init ng mahihirap na panahon para tupukin ang anumang gumagapos sa akin at pumipigil sa malaya kong pagsunod sa Inyo. Itawid po Ninyo ako, Panginoon, para maging patotoo ang buhay ko na walang ibang Diyos na makapagliligtas na tulad Ninyo. Gawin po Ninyo akong tapat na kasama ng iba na dumaraan sa sarili nilang apoy. Sa pangalan ni Jesus, amen.$q$, NULL),
  (DATE '2026-12-12', $q$Ang Patotoo ng Taong Mapagmataas$q$, $q$Kilala ng lahat sa bayan si Gregorio. Siya ang may-ari ng pinakamalaking palaisdaan sa lugar, ng tatlong delivery truck, at ng nag-iisang dalawang-palapag na bahay na konkreto sa kanilang kalye. Ipinagmamalaki niya ang lahat ng ito, at sinisiguro niyang alam ito ng mga tao.

Huli kung magpasahod siya sa kanyang mga trabahador at tinatawanan pa niya sila kapag nagrereklamo. "Kung ayaw n'yo, maraming iba ang may gusto sa trabaho n'yo." Hindi siya pumupunta sa lamay, kaarawan, o kasal ng kahit sino maliban kung may mapapala siya. "Ginawa ko ang lahat ng ito sa sarili kong kamay," mahilig niyang sabihin. "Wala akong utang na loob kaninuman."

Pagkatapos, isang gabi, habang nagbibilang ng pera sa kanyang mesa, biglang hindi na gumana ang kaliwang kamay ni Gregorio. Namanhid ang kanyang mukha. Sinubukan niyang sumigaw pero hindi niya mabuo ang mga salita.

Si Tomas, ang pinakamatagal niyang katiwala, ang nakakita sa kanya at nagmadaling dalhin siya sa ospital sa likod ng isang trak ng isda.

Mild stroke daw sabi ng mga doktor. Nabawi niya ang karamihan ng kanyang lakas sa mga sumunod na buwan. Pero may kumalas sa loob niya. Habang nakahiga sa kama sa ospital, hindi siya makapagbilang ng pera o makapag-utos. Ang tanging kaya niya ay humiga roon at matakot.

Dinadalaw siya ni Tomas linggo-linggo. Ipinapanalangin siya ng pamilya ni Tomas. Minsang dumating ang pastor ni Tomas at umupo lang sa tabi niya at nagkuwento tungkol kay Jesus, ang Isang dumating hindi para sa mga mapagmataas kundi para sa mga nakaaalam na kailangan nila Siya.

Makalipas ang isang taon, tinipon ni Gregorio ang lahat ng kanyang trabahador sa palaisdaan. Naghanda siya ng malaking tanghalian. Nang makakain na ang lahat, tumayo siya, medyo pasuray-suray.

"Kailangan kong ikuwento sa inyo ang nangyari sa akin," sabi niya. Pumiyok ang kanyang boses. "Akala ko ako ang gumawa ng lahat. Mali ako. Pinakumbaba ako ng Diyos, at pagkatapos ay iniligtas ako ng Diyos."

Pagkatapos, itinaas niya ang sahod ng lahat.$q$, $q$Kakaiba ang kabanata 4. Isinulat ito bilang liham mula mismo kay Nebuchadnezzar, ipinadala "sa mga tao ng bawat bansa at wika" (t. 1). Ang mapagmataas na haring dating humihingi ng pagsamba sa kanyang gintong rebulto ay nagsasabi na ngayon sa buong mundo tungkol sa kadakilaan ng Diyos ni Daniel.

Nagsisimula siya sa papuri: "Kay dakila ng Kanyang mga tanda, makapangyarihan ng Kanyang mga kababalaghan! Ang Kanyang kaharian ay walang hanggang kaharian" (t. 3). Ito ang parehong haring dating nag-akalang mananatili magpakailanman ang sarili niyang kaharian. Malinaw na may nagbago.

Pagkatapos ay ikinuwento niya ang nangyari. "Ako, si Nebuchadnezzar, ay panatag sa aking bahay at umuunlad sa aking palasyo" (t. 4). Maginhawa ang buhay. Natalo na ang kanyang mga kaaway, at punô ang kanyang kabang-yaman. Mapanganib ang ganoong uri ng ginhawa. Kapag maayos ang lahat, madaling makalimot sa Diyos.

Pagkatapos ay dumating ang isa pang nakababagabag na panaginip. Muli, nabigo ang kanyang mga pantas. Muli, "sa wakas" ay dumating si Daniel. Kawili-wili na si Daniel ang huling ipinatawag, kahit nakatulong na siya noon. Sa mga dati pa rin niyang eksperto unang lumapit ang hari.

Pansinin na tinatawag pa rin ng hari si Daniel sa kanyang pangalang Babilonyo, Belteshazzar, "ayon sa pangalan ng aking diyos." Sinasabi rin niyang nasa kanya "ang espiritu ng mga banal na diyos." May natutunan na si Nebuchadnezzar, pero kulang pa rin ang pagkaunawa niya sa Diyos. Hindi pa tapos ang Diyos sa kanya.

Sa susunod na linggo, makikita natin ang panaginip at kung paano pinakumbaba ng Diyos ang mapagmataas na haring ito. Pero alam na natin kung paano ito nagtatapos: sa isang patotoo. Ang layunin ng Diyos sa pagpapakumbaba sa atin ay hindi kailanman para wasakin tayo. Ito ay para dalhin tayo sa Kanya.$q$, $q$Itinuturo sa akin ng talatang ito na kayang baguhin ng Diyos kahit ang pinakamapagmataas na puso. Mula sa paghingi ng pagsamba, nagpahayag si Nebuchadnezzar ng kadakilaan ng Diyos sa buong mundo. Nagbibigay ito sa akin ng pag-asa para sa mga taong sinukuan ko na, at nagbibigay din ito ng pag-asa para sa sarili ko.

Binabalaan din ako ng mga salitang "panatag" at "umuunlad." Inaamin ko na pinakanalalayo ako sa Diyos kapag maginhawa ang buhay. Kapag bayad ang mga bayarin at malusog ang lahat, umiikli ang mga panalangin ko at humihina ang pag-asa ko sa Diyos. Dapat kong hilingin sa Panginoon na panatilihin akong mapagpakumbaba at malapit sa Kanya, lalo na sa magagandang panahon.

Napansin ko rin na sa mga dati niyang eksperto unang tumawag ang hari, bago kay Daniel. Dahil alam kong madalas akong tumatakbo muna sa mga dati kong pinagkukunan ng ginhawa bago bumaling sa Diyos, sisikapin kong gawin Siyang una kong tatawagan, hindi huling paraan.

Dahil ginagawang patotoo ng Diyos ang mga taong pinakumbaba Niya, hindi ko itatago ang mga aral na itinuro Niya sa akin sa mahihirap na panahon. Ngayong linggo, ibabahagi ko sa isang tao ang isang paraan kung paano ako pinakumbaba ng Diyos at inilapit sa Kanya.$q$, $q$Kataas-taasang Diyos, walang hanggan po ang Inyong kaharian at nananatili magpakailanman ang Inyong kapangyarihan. Salamat po na kaya N'yong baguhin kahit ang pinakamapagmataas na puso, kasama na ang akin. Panatilihin po Ninyo akong mapagpakumbaba kapag madali ang buhay, at huwag N'yong hayaang ilayo ako ng ginhawa sa Inyo. Tulungan po Ninyo akong lumapit muna sa Inyo, hindi sa huli. Bigyan po Ninyo ako ng tapang na ikuwento sa iba ang ginawa N'yo sa buhay ko. At kumilos po Kayo sa puso ng mga mapagmataas na taong mahal ko, para makilala nila Kayo. Sa pangalan ni Jesus, amen.$q$, $q$Ngayong linggo, pinanood natin ang Diyos ng langit na ipinapakita ang Kanyang kapangyarihan sa Babilonia. Noong Lunes, humarap si Daniel sa hari dala ang sagot, pero ibinigay niya ang lahat ng papuri sa "Diyos sa langit na naghahayag ng mga hiwaga." Noong Martes, natutunan natin na bawat makalupang kaharian ay tulad ng rebultong mauuwi sa alikabok, pero ang kaharian ng Diyos, ang batong hindi tinapyas ng kamay ng tao, ay mananatili magpakailanman. Noong Miyerkoles, yumukod ang buong imperyo sa harap ng isang gintong rebulto, maliban sa tatlong binata. Noong Huwebes, sinabi nila sa hari, "Kahit hindi Niya kami iligtas, hindi kami yuyukod." Noong Biyernes, sinalubong sila ng Diyos sa apoy, at may ikaapat na Lalaking lumakad kasama nila. Ngayong araw, sinimulan nating basahin ang sariling patotoo ng mapagmataas na hari kung paano siya binago ng Diyos.

Sa susunod na linggo, maririnig natin ang kabuuan ng kuwento ni Nebuchadnezzar: isang malaking punong pinutol, isang haring pinakumbaba, at isang pusong naibalik. Pagkatapos, makikilala natin ang kanyang kahalili, si Belshazzar, sa isang magulong handaan kung saan may mahiwagang kamay na sumulat sa pader. 🏁$q$),
  (DATE '2026-12-14', $q$May Ugat Pa ang Tuod$q$, $q$Mas matanda pa sa sinuman sa kalye ang lumang puno ng mangga sa bakuran ni Lola Remedios. Umaabot ang mga sanga nito sa tatlong bahay. Tuwing tag-init, napakarami nitong bunga kaya pinupuno ni Lola Remedios ang mga palanggana at ipinamimigay sa bawat kapitbahay. Naglalaro ang mga bata sa lilim nito. Pumaparada sa ilalim nito ang mga tricycle driver para magpahinga tuwing tanghali. Buong taon, may mga ibong namumugad dito.

"Pinakakain ng punong 'yan ang kalahati ng kalye," madalas sabihin ng mga tao.

Pagkatapos ay dumating ang isang malakas na bagyo. Sa kalagitnaan ng gabi, nabali ang isang sangang kasinlaki ng jeepney at bumagsak sa bubong ng kapitbahay. Kinaumagahan, dumating ang mga tauhan ng munisipyo dala ang mga chainsaw. Bulok na raw ang loob ng puno. Kailangan na itong putulin.

Pinanood ng apo ni Lola Remedios na si Kenneth mula sa bintana ang sunud-sunod na pagbagsak ng mga sanga. Pagsapit ng hapon, isang malapad at pangit na tuod na lang ang natira. Mukhang hubad ang kalye. Wala na ang mga ibon.

"Lola, bakit po hindi rin nila binunot ang tuod?" tanong ni Kenneth.

"Pinakiusapan ko sila na huwag na," sabi niya. "Maayos pa ang mga ugat. Ang loob lang ng puno ang bulok."

Hindi ito naintindihan ni Kenneth. Ilang buwang nakatayo lang doon ang tuod. Ginagawa itong upuan ng mga tao.

Pagkatapos, isang umaga matapos ang mga pag-ulan, tumakbo si Kenneth papasok sa bahay na sumisigaw. "Lola! Lola! Halika po, tingnan n'yo!"

Sa gilid ng lumang tuod, may tatlong matingkad na berdeng usbong na tumagos sa balat ng kahoy. Maliliit lang ang mga ito, pero buhay.

Dahan-dahang lumuhod si Lola Remedios at hinawakan ng daliri ang isa. "Nakita mo?" nakangiti niyang sabi. "Pinutol nila ang bulok. Pero hangga't nasa lupa pa ang mga ugat, may pag-asa."

Tinalian ni Kenneth ng pulang laso ang tuod para walang umupo sa mga bagong usbong.$q$, $q$Inilalarawan ngayon ni Nebuchadnezzar ang kanyang ikalawang dakilang panaginip. Nakakita siya ng isang napakalaking punong nasa gitna ng lupa. Umaabot ito sa langit at kitang-kita kahit saan. Maganda ito at mabunga. Nagpapahinga sa lilim nito ang mga hayop, namumugad sa mga sanga nito ang mga ibon, at "mula rito ay napakain ang bawat nilalang" (t. 12).

Larawan ng kapangyarihan ng hari ang puno. At pansinin na hindi ito puro masama. Ang kanyang kaharian ay nagbigay ng pagkain, kaayusan, at proteksyon sa maraming tao. Binibigyan ng Diyos ng kapangyarihan ang mga lider para pagpalain nila ang mga nasa ilalim nila.

Pero pagkatapos ay bumaba mula sa langit ang isang "bantay, isang banal" na may utos: "Putulin ang puno." Hahubaran ito ng mga sanga, dahon, at bunga. Mas nakakatakot pa, ang taong kinakatawan ng puno ay mawawala sa sarili niyang isip at mamumuhay na parang hayop "hanggang lumipas sa kanya ang pitong panahon."

Bakit? Ibinibigay ng talata 17 ang layunin: "upang malaman ng mga nabubuhay na ang Kataas-taasan ang naghahari sa kaharian ng sangkatauhan at ibinibigay ito sa sinumang Kanyang naisin, at inilalagay rito ang pinakaabang tao." Ito ang pangunahing tema ng Daniel. Akala ng mga hari, sila ang naghahari, pero ang Diyos ang naghahari sa kanila.

Pero may sinag ng pag-asa sa madilim na panaginip na ito. "Iwan ang tuod at ang mga ugat nito sa lupa" (t. 15). Totoo ang hatol, pero hindi ito ang katapusan. Plano ng Diyos na ibagsak ang hari, hindi para wasakin siya, kundi para magising siya sa katotohanan.

Ganyan din ang pakikitungo ng Diyos sa Kanyang bayan. Maaaring malalim ang sugat ng Kanyang pagdidisiplina, pero iniiwan Niya ang mga ugat. Ang layunin Niya ay hindi kailanman pagwasak, kundi pagpapanumbalik.$q$, $q$Itinuturo sa akin ng talatang ito na anumang impluwensyang ibinibigay sa akin ng Diyos ay para pagpalain ang iba. Tulad ng malaking puno, ang aking tahanan, trabaho, at posisyon ay dapat maging lugar kung saan nakakatagpo ang mga tao ng kanlungan at pagkalinga. Dapat kong itanong sa Panginoon kung ang mga taong nasa pangangalaga ko ay napapakain at naiingatan, o ginagamit ko lang para sa sarili kong kapakinabangan.

Pinaaalala rin sa akin na ang Kataas-taasan ang naghahari. Gaano man ako lumakas o magtagumpay, hindi ako ang may hawak. Dahil alam kong kayang ibagsak ng Diyos kahit ang pinakamakapangyarihang puno, sisikapin kong hawakan nang bukas-palad ang aking mga naabot.

Pero ang pinakanakaaaliw sa akin ay ang tuod na iniwan sa lupa. Inaamin ko na may mga panahong pinutol ng Diyos ang ilang bagay sa buhay ko, at masakit iyon. Hindi ko iyon naintindihan noon. Ngayon, nakikita ko na inaalis Niya ang bulok para may bagong tumubo.

Dahil laging iniiwan ng pagdidisiplina ng Diyos ang mga ugat, hindi ako mawawalan ng pag-asa kapag pinupungusan Niya ako. Kung nasa panahon ako ng kawalan ngayon, magtitiwala ako na maaari pa ring dumating ang bagong buhay. At maghahanap ako ng isang taong makakanlungan at mapalalakas ko ang loob ngayong linggo.$q$, $q$Kataas-taasang Diyos, Kayo po ang naghahari sa bawat kaharian, bawat lider, at bawat buhay. Salamat po sa mga kaloob at impluwensyang ibinigay N'yo sa akin. Tulungan po Ninyo akong gamitin ang mga ito para pagpalain ang iba at hindi lang ang sarili ko. Kapag pinuputol N'yo ang mga bagay sa buhay ko na bulok, bigyan po Ninyo ako ng biyayang magtiwala sa Inyo. Salamat po na laging iniiwan ng Inyong pagdidisiplina ang mga ugat at hindi N'yo kailanman sinusukuan ang Inyong mga anak. Magpatubo po Kayo ng bagong buhay mula sa mga tuod ng buhay ko, para sa Inyong kaluwalhatian. Sa pangalan ni Jesus, amen.$q$, NULL),
  (DATE '2026-12-15', $q$Isang Gupit at Isang Mabigat na Katotohanan$q$, $q$Halos sampung taon nang ginugupitan ni Wilfredo si Mr. Arcilla tuwing ikalawang linggo. Si Mr. Arcilla ang may-ari ng pinakamalaking hardware store sa bayan, at lagi siyang dumarating nang eksaktong alas-kuwatro, umuupo sa parehong upuan, at nagsasalita sa buong oras.

Marami nang alam si Wilfredo tungkol sa kanya. Alam niyang sinisigawan ni Mr. Arcilla ang kanyang mga trabahador at kinakaltasan ang sahod nila sa maliliit na pagkakamali. Alam niyang tinanggal ang isa sa mga dati niyang delivery boy dahil nahuli ito sa araw na isinugod sa ospital ang nanay nito. Takot ang nararamdaman ng mga tao sa bayan kapag pinag-uusapan si Mr. Arcilla, hindi kailanman pagmamahal.

Isang hapon, mas tahimik si Mr. Arcilla kaysa karaniwan. "Ayaw ng anak ko na siya ang magpatakbo ng tindahan," sabi niya sa wakas. "Ayaw raw niyang maging katulad ko. Makapaniwala ka ba roon?"

Patuloy sa paggupit si Wilfredo. Matatag ang kanyang mga kamay, pero kumakabog ang kanyang dibdib. Puwede siyang tumango at sumang-ayon na lang, gaya ng lagi niyang ginagawa. O puwede niyang sabihin ang totoo.

"Sir," maingat niyang sabi, "puwede po ba akong magsabi ng isang bagay? Puwede po kayong maghanap ng ibang barbero pagkatapos kung magagalit kayo."

Tiningnan siya ni Mr. Arcilla sa salamin. "Sige."

"Mabait po kayo sa akin. Lagi kayong nagbabayad sa oras at malaki magbigay ng tip. Pero takot po sa inyo ang mga trabahador ninyo, sir. At sa tingin ko po, nakikita iyon ng anak ninyo." Ibinaba niya ang gunting. "Sinasabi ko po ito dahil umaasa akong hindi pa huli ang lahat. Kung magsisimula kayong maging mabait sa kanila, baka ibang tatay na ang makita niya."

Tumahimik ang buong barberya. Sigurado si Wilfredo na kawawala lang ng kanyang pinakamagandang suki.

Tumayo si Mr. Arcilla, nagbayad, at lumabas nang walang imik.

Makalipas ang dalawang linggo, eksaktong alas-kuwatro, bumalik siya. Umupo siya at tahimik na nagsabi, "Tinaasan ko ang sahod ng mga delivery boy. Napansin ng anak ko."$q$, $q$Nang marinig ni Daniel ang panaginip, siya ay "nalito, at binagabag siya ng kanyang mga isip" (t. 19). Naintindihan niya mismo ang ibig sabihin nito, at ayaw niya itong sabihin. Napansin pa ito ng hari at sinabihan siyang huwag matakot.

Nakagugulat ang unang mga salita ni Daniel: "Panginoon ko, nawa'y sa mga napopoot sa inyo mangyari ang panaginip." Tunay na may malasakit si Daniel sa haring ito. Ito ang lalaking wumasak sa Jerusalem at nagdala kay Daniel sa pagkatapon. Pero hindi ikinatuwa ni Daniel ang pagpapahayag ng kanyang hatol. Sana raw ay sa iba na lang ito.

Gayunman, sinabi niya nang malinaw ang katotohanan: "Kayo, O hari, ang punong iyon!" (t. 22). Itataboy ang hari mula sa mga tao at mamumuhay na parang hayop "hanggang kilalanin ninyo na ang Kataas-taasan ang naghahari" (t. 25). Pero ang tuod ay nangangahulugang may pag-asa. Babalik ang kanyang kaharian "sa sandaling kilalanin ninyo na ang Langit ang naghahari" (t. 26).

Pagkatapos ay gumawa si Daniel ng mas matapang pang bagay. Binigyan niya ang hari ng personal na payo: "Talikuran ninyo ang inyong mga kasalanan sa pamamagitan ng paggawa ng tama, at ang inyong mga kasamaan sa pamamagitan ng pagkaawa sa mga inaapi" (t. 27). Hindi siya nagsalita nang pangkalahatan. Pinangalanan niya ang mga tiyak na kasalanan ng hari: kayabangan at kalupitan sa mahihina. At nag-alok siya ng daan palabas: ang pagsisisi ay maaaring magdulot ng "pagpapatuloy ng inyong kasaganaan."

Ganito ang anyo ng pagsasalita ng katotohanan nang may pag-ibig. Magalang si Daniel, mahabagin, at tapat. Hindi niya binola ang hari, at hindi rin niya ito inatake. Sinabi niya ang katotohanan dahil gusto niyang maligtas ito.

Tinatawag pa rin ng Diyos ang Kanyang bayan na magsalita ng mabibigat na katotohanan nang may pag-ibig, hindi para manalo sa pagtatalo, kundi para maibalik ang mga tao sa Kanya.$q$, $q$Itinuturo sa akin ng talatang ito na minsan, ang tunay na pag-ibig ay nangangailangan ng mabibigat na salita. Puwedeng pinalambot ni Daniel ang mensahe o nanahimik na lang para protektahan ang sarili. Sa halip, sinabi niya sa hari ang katotohanan dahil may malasakit siya rito. Inaamin ko na madalas akong nananahimik kapag ang isang taong kilala ko ay papunta sa maling direksyon. Sinasabi ko sa sarili ko na hindi ko iyon problema, pero kadalasan, natatakot lang ako sa magiging reaksyon niya.

Hinahamon din ako ng puso ni Daniel. Hindi niya ikinatuwa ang paghahatid ng hatol. Binagabag siya nito at sana raw ay sa iba na lang ito bumagsak. Dapat kong hilingin sa Panginoon na bigyan ako ng parehong habag, para kapag kailangan kong itama ang isang tao, gagawin ko ito nang may luha at hindi nang may kayabangan.

Dahil sa halimbawa ni Daniel, sisikapin kong maging tapat at tiyak, pero laging magalang at mabait. Ituturo ko rin ang mga tao sa pag-asa ng pagsisisi, hindi lang sa problema.

Dahil alam kong maaaring gusto akong gamitin ng Diyos para balaan ang isang taong mahal ko, ipapanalangin ko ngayong linggo ang isang taong kailangang makarinig ng mapagmahal na katotohanan. Kung bubuksan ng Diyos ang pinto, magsasalita ako nang mahinahon at ipagkakatiwala ko sa Kanya ang resulta.$q$, $q$Panginoon, bigyan po Ninyo ako ng tapang at habag ni Daniel. Patawarin po Ninyo ako sa mga pagkakataong nanahimik ako dahil natakot ako sa iisipin ng mga tao. Kapag ang isang taong mahal ko ay papunta sa kapahamakan, tulungan po Ninyo akong sabihin ang katotohanan nang may kahinahunan at paggalang. Ilayo po Ninyo ako sa kayabangan kapag itinatama ko ang iba, at ipaalala po Ninyo ang sarili kong pangangailangan sa Inyong awa. Gamitin po Ninyo ang aking mga salita para ibalik ang mga tao sa Inyo, kung saan laging may pag-asa para sa mga tumatalikod sa kanilang mga kasalanan. Sa pangalan ni Jesus, amen.$q$, NULL),
  (DATE '2026-12-23', $q$Mga Bibig na Isinara$q$, $q$Labinlimang taon nang nagmamaneho ng tricycle si Ramil sa kanilang bayan. Alam ng lahat sa terminal na siya ang nagsasauli ng mga naiwang cellphone at wallet. "Honest Ramil," biro sa kanya ng ibang drayber.

Kaya hindi siya makapaniwala nang dumating sa terminal ang isang babae isang umaga, sumisigaw at tinuturo siya.

"Siya 'yon! Ninakaw niya ang bag ko! Nandoon ang sahod ko!"

Sumakay ang babae sa tricycle niya noong nakaraang gabi. Pag-uwi niya, sabi niya, wala na ang kanyang bag. Nagkumpulan ang mga tao. Umiling ang ilan. Nagsimula namang mag-post sa social media ang iba: "Mag-ingat sa tricycle driver na ito!" Daan-daang beses na na-share ang isang post, kasama ang litrato ni Ramil.

Pinapunta si Ramil ng pulis para tanungin. Nang gabing iyon, hindi siya makatulog. Nakaupo sa tabi niya sa bangko sa labas ng kanilang bahay ang asawa niyang si Divina, hawak ang kanyang kamay. Tumawag at nag-message ang mga suki niyang pasahero para sabihing naniniwala sila sa kanya. Ang presidente ng kanilang terminal, isang mas matandang drayber na nagngangalang Fernando, ay pumunta sa barangay hall kinaumagahan at humingi ng CCTV footage mula sa kalye kung saan bumaba ang babae.

Pagsapit ng tanghali, tumatakbong dumating si Fernando sa terminal, iwinawagayway ang kanyang cellphone.

Malinaw ang video. Bumaba ang babae sa tricycle ni Ramil na nakasabit sa balikat ang bag. Dalawampung minuto siyang nakipagkuwentuhan sa isang kaibigan sa kanto, inilapag ang bag sa isang bangko, at umalis nang hindi ito dala. Makalipas ang ilang minuto, dinampot ito ng isang estranghero.

Bumalik ang babae sa terminal kinabukasan nang nakayuko. Humingi siya ng tawad kay Ramil sa harap ng lahat at binura ang kanyang post. Natahimik ang mga taong nag-share nito.

Tumango lang si Ramil. "Okay lang po, ma'am. Sana po mahanap n'yo ang bag n'yo."

Pagkatapos ay bumalik na siya sa trabaho.$q$, $q$Kakila-kilabot ang gabing pinagdaanan ng hari. Tumanggi siyang kumain, tumanggi sa libangan, at hindi makatulog. Sa unang liwanag ng bukang-liwayway, tumakbo siya sa yungib at sumigaw, "O Daniel, lingkod ng buhay na Diyos, nailigtas ka ba ng iyong Diyos...?" (t. 20).

Mula sa kadiliman, narinig ang mahinahong tinig ni Daniel: "Ipinadala ng aking Diyos ang Kanyang anghel at isinara ang bibig ng mga leon. Hindi nila ako sinaktan" (t. 22). Buong gabing kasama ng matanda ang mga gutom na leon at lumabas siya nang walang kahit isang galos. Sinasabi sa atin ng talata 23 kung bakit: "dahil nagtiwala siya sa kanyang Diyos."

Kawili-wili na malamang ay mas payapa pa si Daniel nang gabing iyon kaysa sa hari. Hindi laging inaalis ng pananampalataya ang mga leon, pero nagbibigay ito ng kapayapaan sa loob ng yungib.

Pagkatapos ay dumating ang isang mabigat na bahagi ng kuwento. Inihagis ng hari sa yungib ang mga nagparatang kay Daniel, kasama ang kanilang mga asawa at anak, at agad silang pinatay ng mga leon. Malupit na desisyon ito ng hari, ayon sa malulupit na kaugalian noong panahong iyon. Tapat itong itinatala ng Bibliya, pero hindi nito ito pinupuri. Sinasabi mismo ng kautusan ng Diyos na hindi dapat parusahan ang mga anak dahil sa mga kasalanan ng kanilang mga magulang. Ang ipinapakita ng talata ay nagbalak ng kamatayan ang mga nagparatang para sa isang taong walang sala, at bumalik sa kanila ang bitag na inilatag nila.

Pagkatapos ay nagpadala si Dario ng utos sa buong imperyo: ang Diyos ni Daniel "ang buhay na Diyos, at Siya'y nananatili magpakailanman... Siya'y nagliligtas at sumasagip" (t. 26–27).

Matagal pagkatapos ni Daniel, may isa pang walang-salang Lalaki na hinatulan sa pamamagitan ng isang sabwatan. Inilagay Siya sa isang libingan, at tinakpan ng bato at tinatakan ito. Pero sa ikatlong araw, iginulong ang bato. Lumabas si Jesus nang buhay, at hindi Siya napigilan kahit ng kamatayan mismo.$q$, $q$Itinuturo sa akin ng talatang ito na kaya ng Diyos na isara ang bibig ng mga leon, mga totoong leon man o ang mga "leon" ng takot, maling paratang, at panganib sa sarili kong buhay. Buong gabing nasa yungib si Daniel, pero hindi siya nag-iisa at hindi siya napinsala. Inaamin ko na kapag nakaharap ako sa nakakatakot na sitwasyon, madalas ay nawawala na ang aking kapayapaan bago pa man dumating ang panganib.

Namangha ako na nakatulog si Daniel sa gitna ng mga leon habang hindi makatulog ang hari sa kanyang palasyo. Dahil alam kong nagmumula ang kapayapaan sa pagtitiwala, hindi sa kumportableng kalagayan, dapat kong hilingin sa Panginoon na bigyan ako ng parehong mahinahong pagtitiwala sa Kanya.

Pinaaalala rin sa akin na nakikita ng Diyos kapag ako'y pinararatangan nang mali. Hindi ko kailangang labanan ang bawat laban o ipagtanggol ang sarili nang may galit. Dahil ang Diyos ang aking tagapagtanggol, sisikapin kong sagutin ang mga paratang nang may pagtitiis at ipaubaya sa Kanyang mga kamay ang aking reputasyon.

Sa huli, nakikita ko si Jesus sa kuwentong ito: ang Isang walang sala, ang batong tinatakan, at ang pagliligtas sa madaling-araw. Ang Kanyang muling pagkabuhay ang nagbibigay sa akin ng pag-asa na walang yungib, walang libingan, at walang kasinungalingan ang may huling salita.

Ngayong linggo, dadalhin ko sa Diyos sa panalangin ang pinakamalaki kong takot, at pipiliin kong ipagkatiwala ito sa Kanya.$q$, $q$Buhay na Diyos, Kayo po ang nagliligtas at sumasagip, at walang anumang napakahirap para sa Inyo. Salamat po sa pagsasara Ninyo ng bibig ng mga leon sa buhay ko, kahit ang mga hindi ko alam na naroon pala. Kapag natatakot ako, bigyan po Ninyo ako ng kapayapaan ni Daniel. Kapag pinararatangan ako nang mali, tulungan po Ninyo akong magtiwala na ipagtatanggol N'yo ako. Salamat po kay Jesus, ang Isang walang sala na lumabas mula sa tinatakang libingan. Dahil buhay Siya, kaya kong harapin ang bawat yungib nang may pag-asa. Nawa'y akayin ng buhay ko ang iba na manginig sa harap Ninyo at magtiwala rin sa Inyo. Sa pangalan ni Jesus, amen.$q$, NULL),
  (DATE '2026-12-24', $q$Kapag Nagngangalit ang Dagat$q$, $q$Bisperas ng Pasko noon, at nakahanda na ang mesa ng Noche Buena: hamon, queso de bola, spaghetti, at isang malaking plato ng lumpia. Pero bakante ang upuan sa kabisera ng mesa, at may isang cellphone na nakasandal sa pitsel ng juice.

Nasa screen ang kanilang nanay na si Analyn. Caregiver siya sa isang lungsod na libu-libong kilometro ang layo. Madilim ang bintana sa likod niya. Nakangiti siya, pero halata ng kanyang mga anak na pagod siya.

"Merry Christmas, mga anak!" sabi niya.

Labinlimang taong gulang ang panganay niyang si Patricia. Buong linggo itong nagbabasa ng balita. May kaguluhan sa bansang pinagtatrabahuhan ng kanyang nanay: mga protesta, curfew, at usap-usapan ng mas marahas na mangyayari. Gabi-gabi bago matulog, tinitingnan ni Patricia ang cellphone niya para siguraduhing nag-message ang nanay niya.

"Ma," tanong ni Patricia sa wakas, "safe po ba kayo? Nakakatakot po ang balita."

Saglit na naglaho ang ngiti ni Analyn. "Maingay talaga rito," pag-amin niya. "May mga sirena tuwing gabi. Galit ang mga tao. Hindi ako magsisinungaling, anak. Minsan, natatakot ako."

Natahimik ang mesa. Tumigil sa pagkain ng spaghetti ang bunsong si Gabriel.

Pagkatapos ay inilapit ni Analyn ang mukha sa camera. "Pero makinig kayo. Bago ako umalis ng bahay, may sinabi sa akin ang Lola n'yo. Sabi niya, 'Laging magiging maingay at mapanganib ang mundo. Pero kahit kailan, hindi ito nawala sa kamay ng Diyos.' Kaya gabi-gabi, kapag naririnig ko ang mga sirena, iyon ang inaalala ko."

Itinaas niya ang isang maliit at gamit na gamit nang kuwaderno. "Araw-araw, isinusulat ko rito ang isang bagay na ipinagpapasalamat ko. Gusto n'yo bang marinig ang para sa araw na ito?"

Tumango si Patricia habang pinupunasan ang kanyang mga mata.

"Ngayong araw," sabi ni Analyn, nakangiti ulit, "nakikita ko kayong lahat sa bisperas ng Pasko."

Iniabot ni Patricia ang kamay at hinawakan ang screen. Sa labas, nagsimulang pumutok ang mga paputok ng mga kapitbahay.$q$, $q$Ngayong araw, nagbabago ng direksyon ang aklat ng Daniel. Ang unang anim na kabanata ay mga kuwento tungkol sa buhay ni Daniel. Ang huling anim ay nagtatala ng mga pangitaing ibinigay sa kanya ng Diyos tungkol sa hinaharap. Dumating ang pangitaing ito ilang taon bago pa, noong panahon ng paghahari ni Belshazzar.

Nakita ni Daniel "ang apat na hangin ng langit na nagpapagalaw sa malawak na dagat" (t. 2). Sa Bibliya, ang maunos na dagat ay madalas na larawan ng magulo at hindi mapakaling mundo ng mga bansa. Mula rito ay lumabas ang apat na nakakatakot na hayop: isang leong may pakpak ng agila, isang osong may mga tadyang sa bibig, isang leopardong may apat na pakpak at apat na ulo, at isang ikaapat na hayop na "kakila-kilabot at napakalakas," may mga ngiping bakal at sampung sungay.

Pagkatapos ay lumitaw ang isang maliit na sungay, binunot ang tatlong iba pa, may mga matang tulad ng sa tao "at isang bibig na nagsasalita ng mga salitang mapagmataas" (t. 8).

Ano ang ibig sabihin nito? Bukas at sa Sabado, magpapaliwanag pa ang sugo ng Diyos. Sa ngayon, pansinin na kahawig ng pangitaing ito ang panaginip ni Nebuchadnezzar tungkol sa rebulto sa kabanata 2. Maraming guro ng Bibliya ang nakakakita ng parehong apat na kaharian: Babilonia, Medo-Persia, Gresya, at Roma. Pero nagbago ang larawan. Sa kabanata 2, ang mga kaharian ay mukhang isang nakasisilaw na rebultong yari sa mamahaling metal. Ganyan ang tingin ng mga imperyo ng tao sa kanilang sarili. Sa kabanata 7, mukha silang mababangis at nanlalamong hayop. Ganyan sila nakikita ng Diyos kapag naghahari sila nang wala Siya.

Ngayong bisperas ng Pasko, alalahanin na isinilang si Jesus sa panahon ng ikaapat na kahariang iyon, ang Roma. Dumating Siya sa isang mundong punô ng mga halimaw: marahas na mga pinuno, mabibigat na buwis, at takot. Pero dumating pa rin Siya. Habang lalong umiingay ang mundo, lalo nating kailangang alalahanin na nagngangalit lang ang dagat dahil pinahintulutan ito ng Diyos, at may Hari Siyang handang maghari.$q$, $q$Itinuturo sa akin ng talatang ito na madalas ay mararamdaman kong ang mundo ay parang nagngangalit na dagat na punô ng nakakatakot na mga halimaw. Nakita ni Daniel ang makapangyarihang mga imperyong bumabangon, dumudurog sa iba, at nagsasalita ng mga salitang mapagmataas. Inaamin ko na minsan ay pinupuno ako ng takot ng balita. Ang mga digmaan, katiwalian, karahasan, at kawalang-katiyakan ay nagpapaisip sa akin kung may may hawak pa ba.

Pero naaaliw ako dahil alam kong ipinakita ng Diyos kay Daniel ang mga bagay na ito nang maaga. Walang anuman sa kasaysayan ang nakagugulat sa Diyos. Bumabangon lang ang mga halimaw sa loob ng hangganang pinahihintulutan Niya, at maikli ang kanilang panahon.

Ngayong bisperas ng Pasko, pinaaalala sa akin na isinilang si Jesus sa isang mundong halos katulad nito, sa ilalim ng isang malupit at makapangyarihang imperyo. Hindi Niya hinintay na maging payapa muna ang mundo bago Siya dumating. Dumating Siya sa gitna ng kaguluhan para magdala ng kapayapaang hindi kayang ibigay ng mundo.

Dahil dito, sisikapin kong huwag hayaang nakawin ng ingay ng mundo ang aking kapayapaan o kagalakan ngayong panahon ng Pasko. Kapag nababalisa ako dahil sa balita, gagawin kong panalangin ang aking pag-aalala.

Ngayong gabi, bago ako matulog, papangalanan ko ang isang bagay na ipinagpapasalamat ko, at pasasalamatan ko ang Diyos na dumating na ang Prinsipe ng Kapayapaan.$q$, $q$Panginoon, madalas pong maingay, mapanganib, at punô ng takot ang mundo. Pero hindi N'yo ito kailanman nabitawan. Salamat po na nakikita N'yo ang simula hanggang sa wakas at walang kapangyarihang bumabangon nang walang pahintulot N'yo. Ngayong bisperas ng Pasko, salamat po sa pagpapadala Ninyo kay Jesus sa aming sira at maingay na mundo. Kapag natatakot ako, ipaalala po Ninyo na dumating na ang Prinsipe ng Kapayapaan at Siya ay naghahari. Punuin po Ninyo ng Inyong kapayapaan ang aking puso at tahanan ngayong gabi. Sa pangalan ni Jesus, amen.$q$, NULL),
  (DATE '2026-12-25', $q$Ang Haring Bumaba$q$, $q$Noong bisperas ng Pasko, punô ang huling bus papuntang probinsya. Nagsiksikan sa bawat upuan ang mga pamilyang may dalang balikbayan box, mga estudyanteng uuwi para sa bakasyon, at mga manggagawang may dalang mga supot ng regalo. Ang bagong konduktor, isang lalaking may puting buhok na nakasuot ng kupas na damit ng kompanya, ay isa-isang dinaanan ang pasilyo habang nagbubutas ng mga tiket.

Tinulungan niya ang isang matandang babae na iakyat ang mabigat nitong kahon sa lalagyan. Ibinigay niya ang sarili niyang bote ng tubig sa nanay ng isang umiiyak na batang paslit. Nang mapagtanto ng isang batang estudyante na kulang siya ng limampung piso, tahimik niya itong binayaran mismo. Pasado hatinggabi, nang huminto ang bus sa isang kainan sa tabi ng daan, ibinili niya ng mainit na kape ang drayber at tumayo sa labas sa lamig habang kumakain ang lahat.

Dalawampung taon nang nagtatrabaho sa bus company ang drayber na si Elmer. Gusto niya ang bagong konduktor pero medyo nagtataka siya rito. "Bago ka lang, Tay?" tanong niya. "Saan ka naka-assign dati?"

Ngumiti lang ang matanda. "Ah, kung saan-saan."

Makalipas ang dalawang araw, nagdaos ang kompanya ng year-end gathering para sa lahat ng empleyado nito. Nakaupo sa mahahabang mesa ang mga drayber, konduktor, at mekaniko. Pagkatapos ay ipinakilala ang may-ari ng kompanya: si Mr. Lorenzo Dizon, isang lalaking hindi pa nakikita nang personal ng karamihan sa kanila.

Humakbang papunta sa mikropono ang konduktor na may puting buhok.

Muntik nang mabitawan ni Elmer ang kanyang plato.

"Gusto kong maintindihan ang trabaho ninyo," sabi ni Mr. Dizon. "Kaya hindi ako nanatili sa opisina ko. Bumaba ako para sumakay kasama ninyo. Binuhat ko ang mga kahon. Tumayo ako sa lamig. At ngayon, naiintindihan ko na ang ginagawa ninyo araw-araw."

Pagkatapos ay inanunsyo niya ang mga bagong benepisyo para sa bawat drayber at konduktor ng kompanya.

Napailing si Elmer habang tumatawa. "Buong gabi," sabi niya sa mekanikong katabi niya, "kausap ko pala ang amo at hindi ko alam."$q$, $q$Maligayang Pasko! Sa araw na ito, itinataas ni Daniel ang ating mga mata mula sa mga halimaw sa lupa patungo sa silid ng trono sa langit.

"Inilagay ang mga trono, at umupo ang Matanda sa mga Araw" (t. 9). Ito ang Diyos mismo, walang hanggan at dalisay, may kasuotang kasimputi ng niyebe, tronong naglalagablab sa apoy, at di-mabilang na mga anghel na naglilingkod sa Kanya. "Nagtipon ang hukuman, at binuksan ang mga aklat" (t. 10). Maingay ang mapagmataas na mga halimaw, pero ngayon ay nakaupo na ang hukuman ng langit para humatol, at inaalis ang kanilang kapangyarihan.

Pagkatapos ay nakita ni Daniel ang pinakakahanga-hangang tanawin sa lahat: "Isang tulad ng Anak ng Tao na dumarating kasama ng mga ulap ng langit" (t. 13). Mukha Siyang tao, tulad ng isang anak ng tao, pero dumarating Siya sa mga ulap, na sa Kasulatan ay paraan ng pagdating ng Diyos mismo. Lumapit Siya sa Matanda sa mga Araw at tinanggap ang "kapangyarihan, kaluwalhatian, at paghahari" at isang kaharian "na hindi kailanman mawawasak" (t. 14).

Umahon ang mga halimaw mula sa nagngangalit na dagat. Ang Haring ito ay nagmula sa langit. Nilamon ng mga halimaw ang mga tao. Ang Haring ito ay paglilingkuran ng bawat bansa.

Sino Siya? Si Jesus mismo ang sumagot sa tanong na iyan. "Anak ng Tao" ang paborito Niyang tawag sa Kanyang sarili. Sa Kanyang paglilitis, sinabi Niya sa pinakapunong pari, "Makikita ninyo ang Anak ng Tao na nakaupo sa kanan ng Kapangyarihan at dumarating kasama ng mga ulap ng langit" (Marcos 14:62).

Iyan ang himala ng Pasko. Ang Isang darating balang araw sa kaluwalhatian sa mga ulap ay unang bumaba nang may kababaang-loob, isinilang sa isang sabsaban. Naging tunay Siyang tao, isang Anak ng Tao, para mailigtas Niya tayo at maibahagi sa atin ang Kanyang walang-hanggang kaharian.$q$, $q$Itinuturo sa akin ng talatang ito na ang sanggol na isinilang sa Betlehem ay ang Hari ng isang walang-hanggang kaharian. Sa araw ng Pasko, madaling isipin lang ang sabsaban at isang matamis na sanggol. Pero ipinapakita sa akin ni Daniel kung sino talaga ang batang iyon: ang Anak ng Tao na tumatanggap ng lahat ng kapangyarihan, kaluwalhatian, at paghahari mula sa Matanda sa mga Araw.

Namamangha ako na piniling bumaba nang napakapakumbaba ng maluwalhating Haring ito. Hindi Siya nanatiling malayo sa langit. Dumating Siya sa ating mundo, nagkatawang-tao, at lumakad kasama ng mga karaniwang tao. Dahil dito, alam kong nauunawaan Niya ang aking kahinaan, mga pakikibaka, at sakit.

Dahil alam kong babalik Siya sa mga ulap ng langit, hindi ako dapat mamuhay na para bang tungkol lang sa mga regalo at pagkain ang Pasko. Sisikapin kong ipagdiwang ang araw na ito nang ang pagsamba ang nasa gitna, ibinibigay sa aking Hari ang karangalang nararapat sa Kanya.

Gusto ko ring ibahagi ang mabuting balitang ito. Sa paligid ko ngayong araw ay may isang taong nag-iisa, nagdadalamhati, o malayo sa Diyos. Maghahanap ako ng isang taong mapagpapala, sa pamamagitan ng pagbisita, pagtawag, regalo, o isang simpleng salita tungkol sa Haring bumaba para sa atin.

Ngayong araw, yumuyukod ako sa harap ni Jesus, ang Anak ng Tao at Hari ng mga hari.$q$, $q$Matanda sa mga Araw, naghahari po Kayo sa kaluwalhatian at kabanalan magpakailanman. Salamat po sa pagpapadala Ninyo sa Inyong Anak, ang Anak ng Tao, para isilang para sa amin nang may kababaang-loob. Panginoong Jesus, bumaba po Kayo mula sa langit para kami ay maging bahagi ng Inyong walang-hanggang kaharian. Sinasamba ko po Kayo ngayong araw bilang aking Tagapagligtas at Hari. Punuin po Ninyo ng kagalakan at pasasalamat ang aming pagdiriwang, at panatilihin po Ninyong nakatuon sa Inyo ang aking puso. Gamitin po Ninyo ako ngayong araw para ibahagi ang Inyong pag-ibig sa isang taong nangangailangan nito. Dumating po Kayo agad, Panginoon, sa mga ulap ng langit. Sa pangalan ni Jesus, amen.$q$, NULL),
  (DATE '2026-12-28', $q$Hanggang Kailan, Panginoon?$q$, $q$Labinsiyam na taong gulang ang anak ni Perla na si Jerome nang umalis siya ng bahay. Nagkaroon sila ng kakila-kilabot na pagtatalo ng kanyang tatay tungkol sa mga kaibigang sinasamahan niya at sa perang nawawala sa drawer. Ibinalibag ni Jerome ang pinto at hindi na bumalik.

Noong una, may mga naririnig na balita si Perla. May nakakita raw sa kanya sa lungsod. May nagsabing nagtatrabaho siya sa isang car wash. May nagsabing may problema siya. Pagkatapos, sa mahabang panahon, wala nang balita.

Gabi-gabi, iniiwang bukas ni Perla ang ilaw sa beranda. Sinasabi ng asawa niyang si Eliseo na sayang lang ito sa kuryente. Iniiwan pa rin niya itong bukas.

Tuwing Pasko, niluluto niya ang paborito ni Jerome, pork menudo na maraming patatas, at nagtatabi siya ng isang plato. Tuwing kaarawan nito, bumibili siya ng maliit na cake at isinusulat dito ang pangalan nito. Mahinahong sinasabi sa kanya ng mga kaibigan niya na mag-move on na. May mga gabing habang mag-isa siyang naghuhugas ng pinggan, ibinubulong niya, "Hanggang kailan? Hanggang kailan bago siya umuwi?"

Lumipas ang isang taon. Pagkatapos ay tatlo. Pagkatapos ay lima.

Sa ikaanim na taon, isang linggo bago ang Pasko, may kumatok sa pinto nang hatinggabi. Binuksan ito ni Eliseo.

Isang payat na binata ang nakatayo sa ilalim ng ilaw ng beranda, may hawak na plastik na supot. Mukha siyang mas matanda at pagod. Namumula ang kanyang mga mata.

"Pa," sabi ni Jerome. Pumiyok ang kanyang boses. "Isang taon na po akong malinis. May trabaho na po ako. Nakita ko lang po... nakita ko pong bukas pa rin ang ilaw."

Natigilan si Eliseo. Pagkatapos ay niyakap niya ang kanyang anak.

Tumatakbong dumating si Perla mula sa kusina, hawak pa ang sandok. Hindi niya sinabing "Saan ka nanggaling?" Hindi niya sinabing "Bakit hindi ka tumawag?"

Ang sinabi lang niya, "Anak, umupo ka. Mainit pa ang menudo."$q$, $q$Dumating ang pangitain ngayong araw ilang taon matapos ang nasa kabanata 7. Sa pagkakataong ito, nakakita si Daniel ng isang makapangyarihang lalaking tupa na may dalawang sungay na sumusugod sa bawat direksyon. "Walang hayop na makatatayo laban sa kanya" (t. 4). Pagkatapos ay dumating mula sa kanluran ang isang kambing na may isang malaking sungay, napakabilis na para bang hindi sumasayad sa lupa. Dinurog nito ang lalaking tupa at naging napakadakila. Pero "sa kasagsagan ng kanyang kapangyarihan, nabali ang kanyang malaking sungay," at apat na sungay ang tumubo sa lugar nito (t. 8).

Bukas, sasabihin sa atin ng anghel na si Gabriel na ang lalaking tupa ay ang Media at Persia at ang kambing ay ang Gresya. Ipinapakita ng kasaysayan kung gaano ito katumpak na natupad. Mabilis na sumugod pasilangan si Alexander the Great at sinakop ang Imperyong Persiano sa loob lang ng ilang taon. Pagkatapos ay bigla siyang namatay sa edad na mga tatlumpu't dalawa, at hinati ang kanyang kaharian sa apat sa kanyang mga heneral.

Mula sa isa sa mga bahaging iyon ay lumabas ang isang "maliit na sungay" na sumalakay sa bayan ng Diyos, nagpatigil sa araw-araw na paghahandog, at "ibinagsak sa lupa ang katotohanan" (t. 12). Kinikilala siya ng maraming guro ng Bibliya bilang si Antiochus IV, isang pinunong Griyego na lumapastangan sa templo sa Jerusalem mga 170 taon bago si Cristo. Larawan din ang kanyang mga ginawa ng huling kaaway ng bayan ng Diyos.

Pagkatapos ay narinig ni Daniel ang isang anghel na nagtanong ng tanong na itinatanong ng mga mananampalataya sa loob ng maraming siglo: "Hanggang kailan?" (t. 13). Hanggang kailan pahihintulutan ang kasamaan na yurakan ang banal?

Tiyak ang sagot: "2,300 gabi at umaga; pagkatapos ay maibabalik sa wastong kalagayan ang santuwaryo" (t. 14). May hangganang itinakda ng Diyos ang paghihirap. At gaya ng ipinangako, nilinis at naibalik ang templo kalaunan.

Hindi laging sinasabi sa atin ng Diyos kung hanggang kailan. Pero lagi Niyang alam, at laging dumarating ang Kanyang pagpapanumbalik.$q$, $q$Itinuturo sa akin ng talatang ito na nakikita ng Diyos ang pagbangon at pagbagsak ng bawat kapangyarihan at Siya ang naglalagay ng hangganan sa bawat panahon ng paghihirap. Mukhang hindi mapipigilan ang lalaking tupa hanggang dumating ang kambing. Mukhang hindi mapipigilan ang kambing hanggang nabali ang malaki nitong sungay. Inaamin ko na madalas ay labis akong humahanga sa anumang mukhang malakas ngayon, at labis akong natatakot sa anumang mukhang nananalo.

Naaaliw din ako na ang langit mismo ay nagtanong, "Hanggang kailan?" Sinasabi nito sa akin na hindi kakulangan ng pananampalataya ang itanong iyon sa Diyos. Mayroon din akong sariling mga panalanging "hanggang kailan": para sa mga mahal sa buhay na malayo sa Diyos, para sa paggaling, para sa mga sagot, at para sa pagbabago.

Dahil alam kong nagbigay ang Diyos ng tiyak na hangganan sa paghihirap sa pangitain ni Daniel, dapat akong magtiwala na may hangganan din ang aking paghihintay, kahit hindi ko ito nakikita. Darating ang pagpapanumbalik.

Dahil dito, sisikapin kong panatilihing "bukas ang ilaw sa beranda" sa aking mga panalangin. Hindi ako susuko sa pananalangin para sa mga tao at sitwasyong matagal ko nang pinapasan.

Habang nagtatapos ang taong ito, isusulat ko ang mga pangalan ng mga taong hinihintay ko sa Diyos, at mangangako akong patuloy silang ipapanalangin sa bagong taon.$q$, $q$Panginoon ng kasaysayan, itinataas N'yo po ang mga hari at ibinababa sila, at walang anuman ang nasa labas ng Inyong kontrol. Salamat po na may hangganang itinakda N'yo sa bawat panahon ng paghihirap. Alam po Ninyo kung gaano na ako katagal naghihintay at nananalangin. Bigyan po Ninyo ako ng lakas na huwag sumuko. Panatilihin po Ninyong nag-aalab ang aking pananampalataya tulad ng ilaw na iniwang bukas para sa mga mahal ko. Nagtitiwala po ako na sa Inyong perpektong panahon, ibabalik N'yo ang nasira. Salamat po sa pagiging tapat Ninyo kahit mahaba ang paghihintay. Sa pangalan ni Jesus, amen.$q$, NULL),
  (DATE '2026-12-31', $q$Hindi Dahil Karapat-dapat Kami$q$, $q$Mahirap na taon ito para kay Dominic at sa asawa niyang si Leah. Helper ng karpintero si Dominic, at nang malugi ang construction company na pinagtatrabahuhan niya noong Marso, nawalan siya ng trabaho. Nagtitinda ng kakanin si Leah mula sa maliit nilang inuupahang kuwarto, pero hindi ito sapat. Pagsapit ng Disyembre, pitong buwan na silang hindi nakababayad ng upa.

Ang kanilang kasera, si Lola Concepcion, ay isang tahimik na biyudang nakatira sa ground floor. Hindi siya kailanman sumigaw o nagbanta. Buwan-buwan, kapag bumababa si Dominic para sabihing hindi sila makababayad, may isinusulat lang siya sa isang maliit na berdeng kuwaderno at sinasabing, "Naiintindihan ko."

Noong umaga ng Disyembre 31, bumaba si Dominic nang mabigat ang loob. Ilang beses na niyang kinuwenta. Kahit makahanap siya ng tuloy-tuloy na trabaho sa Enero, aabutin ng ilang taon bago niya ito mabayaran. Nagpasya na siyang sabihing aalis na sila.

"Lola," panimula niya, "pasensya na po talaga. Hindi pa po kami nakababayad mula Hunyo. Hindi po kami karapat-dapat na manatili. Aalis na po kami pagkatapos ng Bagong Taon."

Matagal siyang tinitigan ni Lola Concepcion. Pagkatapos ay inilabas niya ang berdeng kuwaderno at binuksan sa isang pahinang punô ng mga numero. Nakilala ni Dominic ang sarili niyang pangalan sa itaas.

Dahan-dahan niyang pinunit ang pahina. Pagkatapos ay hinati niya ito sa dalawa, at hinati ulit.

"Lola, hindi ko po maintindihan. Bakit po?"

"Hindi dahil karapat-dapat kayo," sabi niya nang may maliit na ngiti. "Noong buhay pa ang asawa ko, minsan na rin kaming nasa kalagayan ninyo. May nagpatawad sa amin. Hindi ko iyon kailanman nakalimutan."

Hindi makapagsalita si Dominic. Umakyat siya, kung saan nagluluto si Leah. Tiningnan nito ang kanyang mukha at nabitawan ang sandok.

Nang gabing iyon, habang pinaliliwanag ng mga paputok ang langit, magkahawak-kamay silang nakatayo sa maliit nilang balkonahe. Sa unang pagkakataon sa buong taon, hindi sila natatakot sa bukas.$q$, $q$Ipinagpatuloy ni Daniel ang kanyang panalangin nang may malalim na katapatan. Hindi aksidente ang pagkatapon ng Israel. "Ang buong Israel ay lumabag sa Inyong kautusan" (t. 11). Ang sakunang dumating sa Jerusalem ay eksaktong ibinabala ng Diyos sa Kautusan ni Moises. "Ang PANGINOON nating Diyos ay matuwid sa lahat ng Kanyang ginagawa; gayunma'y hindi namin sinunod ang Kanyang tinig" (t. 14).

Walang idinadahilan si Daniel. Hindi niya sinasabing hindi patas ang Diyos. Hindi niya sinisisi ang Babilonia. Inaamin niyang makatarungan ang hatol ng Diyos.

Pero pagkatapos ay nagbago ang takbo ng panalangin. Inalala ni Daniel kung sino ang Diyos: ang Diyos "na naglabas sa Inyong bayan mula sa lupain ng Egipto sa pamamagitan ng makapangyarihang kamay" (t. 15). Ang Diyos na nagligtas noon ay kayang magligtas muli.

Pagkatapos ay dumating ang puso ng panalangin: "Hindi namin iniharap sa Inyo ang aming mga pagsusumamo dahil sa aming matuwid na mga gawa, kundi dahil sa Inyong dakilang habag" (t. 18).

Iyan ang tanging batayan para makalapit ang sinuman sa Diyos. Hindi ang ating mabubuting gawa, ang ating pagsisimba, o ang ating relihiyosong rekord. Ang Kanyang awa lamang.

Pansinin din kung ano ang pinakamahalaga kay Daniel. Paulit-ulit niyang sinasabi, "alang-alang sa Inyo," "Inyong lungsod," "Inyong bayan," "Inyong pangalan." Ang pinakamalaking malasakit ni Daniel ay ang kaluwalhatian ng Diyos.

At pagkatapos ay nagtapos ang panalangin sa isang masidhing pagsamo: "O Panginoon, makinig Kayo! O Panginoon, magpatawad Kayo! O Panginoon, dinggin at kumilos Kayo!" (t. 19).

Sa huling araw ng taon, ito ang perpektong panalangin para sa atin. Lumilingon tayo at nakikita kung saan tayo nabigo. Pero hindi tayo lumalapit sa Diyos batay sa ating nagawa ngayong taon. Lumalapit tayo dahil sa Kanyang dakilang habag, na pinakamalinaw nating nakikita kay Jesus. At hinihiling natin sa Kanya na makinig, magpatawad, at kumilos sa darating na taon.$q$, $q$Itinuturo sa akin ng talatang ito na hindi ako kailanman makalalapit sa Diyos batay sa sarili kong kabutihan. Habang lumilingon ako sa taong ito, nakikita ko ang maraming paraan kung paano ako nabigo: mga salitang hindi ko dapat sinabi, mga pagkakataong sinayang ko, at mga panahong hindi ko sinunod ang tinig ng Diyos. Tulad ni Daniel, kailangan kong aminin na matuwid ang Panginoon sa lahat ng Kanyang ginagawa, at ako ang nagkulang.

Pero hindi ko kailangang tapusin ang taon sa kahihiyan. Dahil alam kong dinidinig ako ng Diyos "dahil sa Kanyang dakilang habag," dapat akong lumapit sa Kanya nang may pagtitiwala, hindi dahil karapat-dapat ako sa Kanyang tulong, kundi dahil Siya ay maawain. Binuksan na ni Jesus ang daan.

Hinahamon din ako ng malasakit ni Daniel sa pangalan ng Diyos. Inaamin ko na madalas ay tungkol lang sa mga pangangailangan ko ang aking mga panalangin. Dahil ang kaluwalhatian ng Diyos ang pinakamahalaga, sisikapin kong manalangin sa bagong taon nang "alang-alang sa Inyo," hinihiling sa Diyos na kumilos sa mga paraang nagbibigay-karangalan sa Kanyang pangalan.

Ngayong gabi, habang nagtatapos ang taong ito, maglalaan ako ng oras para pasalamatan ang Diyos sa Kanyang awa sa nakalipas na labindalawang buwan. Pagkatapos ay gagawin kong sarili kong panalangin ang panalangin ni Daniel para sa bagong taon: O Panginoon, makinig Kayo! O Panginoon, magpatawad Kayo! O Panginoon, dinggin at kumilos Kayo!$q$, $q$O Panginoon, matuwid po Kayo sa lahat ng Inyong ginagawa, at hindi ko po laging sinunod ang Inyong tinig. Habang nagtatapos ang taong ito, lumalapit po ako sa Inyo hindi dahil sa aking mabubuting gawa, kundi dahil sa Inyong dakilang habag. Salamat po kay Jesus, na sa pamamagitan Niya ay makalalapit ako sa Inyo nang may pagtitiwala. Patawarin po Ninyo ako sa aking mga pagkabigo ngayong taon. Salamat po sa bawat awang ipinakita N'yo sa akin. Sa darating na taon, kumilos po Kayo sa aking buhay, pamilya, simbahan, at bansa alang-alang sa Inyong pangalan. O Panginoon, makinig Kayo! O Panginoon, magpatawad Kayo! O Panginoon, dinggin at kumilos Kayo! Sa pangalan ni Jesus, amen.$q$, NULL)
  ) AS v(entry_date, title_tl, story_tl, explanation_tl, response_tl, prayer_tl, weekly_summary_tl)
 WHERE d.entry_date = v.entry_date
   AND d.church_id = (SELECT id FROM public.churches WHERE slug = 'rosehill')
   AND (d.tl_status IS NULL OR d.tl_status = 'draft');

INSERT INTO public.schema_migrations (version, filename, note)
VALUES ('132', '132_devo_2026_12_tl_final_batch2.sql',
        'S116 Dec 2026 Tagalog final text (2nd reviewer) for Dec 9-12,14-15,23-25,28,31; marked reviewed')
ON CONFLICT (version) DO UPDATE
  SET filename = EXCLUDED.filename, note = EXCLUDED.note, applied_at = now();

SELECT 'the 11 days are reviewed (expect 11)' AS checkpoint,
       CASE WHEN (SELECT count(*) FROM public.devotionals
                   WHERE church_id = (SELECT id FROM public.churches WHERE slug='rosehill')
                     AND entry_date IN (DATE '2026-12-09', DATE '2026-12-10', DATE '2026-12-11', DATE '2026-12-12', DATE '2026-12-14', DATE '2026-12-15', DATE '2026-12-23', DATE '2026-12-24', DATE '2026-12-25', DATE '2026-12-28', DATE '2026-12-31')
                     AND tl_status = 'reviewed') = 11
            THEN 'PASS' ELSE 'FAIL' END AS status
UNION ALL
SELECT 'December reviewed so far (expect 23 if 131 was run)',
       CASE WHEN (SELECT count(*) FROM public.devotionals
                   WHERE church_id = (SELECT id FROM public.churches WHERE slug='rosehill')
                     AND entry_date BETWEEN DATE '2026-12-01' AND DATE '2026-12-31'
                     AND tl_status = 'reviewed') >= 23
            THEN 'PASS' ELSE 'CHECK: run 131 too' END
UNION ALL
SELECT 'ledger 132',
       CASE WHEN EXISTS (SELECT 1 FROM public.schema_migrations WHERE version = '132') THEN 'PASS' ELSE 'FAIL' END;
