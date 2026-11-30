-- migrations/131_devo_2026_12_tl_final_batch1.sql
-- S116 - December 2026 Tagalog, editors' FINAL text for 12 days, published.
--   Dec 1-5, 7 and Dec 16-19, 21-22 (Sundays have no entry).
--   Source: the editors' corrected RCC_Devotional_Guide_2026-12_Daniel_TAGALOG_DRAFT.docx
--   (received Nov 30). Only the Tagalog parts are taken (title, story, explanation,
--   response, prayer, weekly summary). Bible text is NOT touched (stays English/BSB).
--   Each of these days is set to tl_status = 'reviewed' -> members see the Tagalog.
--   A day the Pastor already marked 'reviewed' in Devotional Admin is left as it is.
--   The other 15 December days stay 'draft' (next batch).
-- NEEDS 129 + 130. RUN FLAT (no BEGIN/COMMIT). Idempotent.

UPDATE public.devotionals d
   SET title_tl = v.title_tl, story_tl = v.story_tl, explanation_tl = v.explanation_tl,
       response_tl = v.response_tl, prayer_tl = v.prayer_tl,
       weekly_summary_tl = COALESCE(v.weekly_summary_tl, d.weekly_summary_tl),
       tl_status = 'reviewed', updated_at = now()
  FROM (VALUES
  (DATE '2026-12-01', $q$Nabunot, Pero Hindi Nakalimutan$q$, $q$Sa loob ng apatnapu't dalawang taon, gumigising si Lolo Ernesto bago pa sumikat ang araw upang maglakad sa kanyang palayan . Kabisado niya ang bawat pilapil, bawat padaluyan ng tubig, at kung aling sulok ang unang binabaha kapag umuulan. Pagkatapos, naibenta ang lupa. Itatayo roon ang isang subdivision, at nagkasundo ang kanyang mga anak na panahon na para lumipat siya sa panganay niyang anak sa lungsod.

Nasa ikalabing-apat na palapag ang condo. Malamig ang hangin, tiles ang sahig, at walang lupa kahit saan. Ilang oras na nakatayo si Lolo Ernesto sa bintana, nakatingin sa mga kalsadang dapat sana'y palayan niya.

"Tatay" ang tawag sa kanya ng guwardiya ng gusali. "Lolo ng 14-C" naman ang tawag ng mga kapitbahay. Masyadong abala sa gadgets ang mga apo niya para itanong kung ano ang buhay sa bukid. May mga gabing pakiramdam niya ay isa siyang taong walang pangalan.

Isang umaga, nakita siya ng apo niyang si Bianca sa maliit na balkonahe. Pinupunit niya ang isang lumang sako ng bigas na palihim niyang dinala mula sa probinsya. Sa loob nito ay isang dakot ng lupa mula sa bukid at isang maliit na supot ng mga binhi.

"Lolo, ano po ang ginagawa n'yo?"

"Inaalala ko kung sino ako," sabi niya.

Sa loob ng isang buwan, luntian na ang balkonahe sa pechay, kamatis, at kangkong na nakatanim sa mga lumang lata ng pintura. Humingi ng ilang punla ang guwardiya. Gusto namang matutong magtanim ng herbs ng isang batang nurse sa katabing unit. Hindi nagtagal, nagtuturo na si Lolo Ernesto ng isang maliit na klase tuwing Sabado sa roof deck ng gusali, at si Bianca ang kanyang katulong.

"Inilipat nila ako," sabi niya kay Bianca isang hapon, habang ang kanyang mga kamay ay kayumanggi dahil sa lupa, "pero hindi nila ako nabunot. May mga bagay na dala-dala mo sa loob."

Tinitigan siya ni Bianca, talagang tinitigan, sa unang pagkakataon matapos ang mahabang panahon. "Lolo," sabi niya, "puwede n'yo po ba akong turuang magtanim ng palay balang araw?"

Tumawa siya hanggang mangilid ang luha sa kanyang mga mata.$q$, $q$Nagsisimula ang aklat ng Daniel sa isang sakuna. Pinalibutan ng hukbo ng Babilonia ang Jerusalem, at bumagsak ang lungsod. Binihag ang hari ng Juda. Kinuha ang mga banal na kagamitan mula sa templo ng Diyos at inilagay sa kabang-yaman ng isang diyos-diyosan. Sa sinumang nakamasid, mukhang nanalo ang mga diyos ng Babilonia.

Pero tingnan nang mabuti ang talata 2: "Ibinigay ng Panginoon sa kanyang kamay si Jehoiakim na hari ng Juda." Akala ni Nebuchadnezzar, siya ang may hawak ng lahat. Hindi pala. Ang Diyos ang may hawak. Nangyari ang trahedyang ito dahil pinahintulutan ito ng Diyos, bilang pagdidisiplina sa matagal nang kawalang-katapatan ng Kanyang bayan. Binalaan Niya sila sa pamamagitan ng sunud-sunod na propeta. Kahit sa paghatol, nasa Kanyang trono pa rin ang Diyos.

Pagkatapos, kumitid ang kuwento sa ilang kabataan. Gusto ni Nebuchadnezzar ang pinakamahuhusay na binata ng Juda. Tuturuan niya sila ng wika at panitikan ng Babilonia, pakakainin mula sa kanyang hapag, at gagawing tapat na mga lingkod. Pati ang mga pangalan nila ay pinalitan. Ang ibig sabihin ng Daniel ay "Ang Diyos ang aking hukom." Ang Hananias ay "mapagpala ang Panginoon." Ang Misael ay nagtatanong, "sino ang katulad ng Diyos?" Ang Azarias ay "tumutulong ang Panginoon." Ang mga bago nilang pangalan ay pumaparangal naman sa mga diyos ng Babilonia.

Simple lang ang layunin ng Babilonia: baguhin ang kanilang isip, mga gawi, at pagkakakilanlan hanggang makalimutan nila kung kanino sila nabibilang.

Ginagawa pa rin ito ng mundo hanggang ngayon. Gusto nitong palitan ang pangalan natin, sinasabing, tayo ay kung magkano lang ang kinikita natin, kung ano ang pag-aari natin, o kung ano ang tingin ng ibang tao sa atin. Pero hindi kayang burahin ng bagong tatak ang Diyos na umangkin sa iyo bilang Kanya. Maaaring nabunot ka sa mula sa iyong pinagmulan, pero hindi ka kailanman nakalimutan. Ang Panginoong naghari sa Babilonia ay naghahari pa rin sa kalagayan mo ngayon.$q$, $q$Itinuturo sa akin ng talatang ito na kahit binaligtad na ang buhay ko, hindi nawawalan ng kontrol ang Diyos. Gumuho ang mundo ni Daniel noong bata pa siya. Nawala ang kanyang tahanan, ang kanyang kalayaan, at pati ang kanyang pangalan. Pero ang pinakaunang sinasabi ng Kasulatan tungkol sa sakunang iyon ay ang Panginoon ang kumikilos.

Inaamin ko na kapag nagkakagulo ang mga bagay, madalas kong iniisip na lumayo na ang Diyos. Tinitingnan ko ang mga nawala sa akin at sinasabi kong nakalimutan na ako. Pinaaalala sa akin ng Daniel 1 na naghahari ang Panginoon kahit sa mahihirap na kabanata ng buhay, at kaya Niyang gamitin ang masakit na panahon para sa layuning hindi ko pa nakikita.

Nakikita ko rin kung paano ako tahimik na hinuhubog ng mundo. Hindi ito laging sumisigaw. Minsan, sinasanay lang ako nito, sa araw-araw, na mag-isip, magnais, at mamuhay tulad ng lahat ng nasa paligid ko. Dahil dito, dapat kong bantayan kung ano ang ipinapasok ko sa isip ko at alalahanin kung kaninong pangalan ang dala ko.

Sisikapin kong simulan ang bawat araw sa pag-alala kung sino ako kay Cristo: pinili, minamahal, at pag-aari Niya. Anumang tatak ang ibigay sa akin ng tao, uunahin kong sagutin ang pangalang ibinigay sa akin ng Diyos.$q$, $q$Makapangyarihang Panginoon, salamat po na walang anuman sa buhay ko ang nasa labas ng Inyong kamay. Kapag pakiramdam ko'y nabunot ako at naliligaw, ipaalala po Ninyo na nakikita N'yo pa rin ako at naghahari pa rin Kayo sa bawat panahon. Patawarin po Ninyo ako sa mga pagkakataong nag-alinlangan ako sa Inyo kapag nagkakagulo ang lahat. Bantayan po Ninyo ang aking puso at isip mula sa tahimik na panggigipit na maging katulad ng mundo sa paligid ko. Tulungan N'yo po akong alalahanin na ako'y sa Inyo, at nawa'y dalhin ng buhay ko ang Inyong pangalan nang may karangalan saanman N'yo ako ilagay. Sa pangalan ni Jesus, amen.$q$, NULL),
  (DATE '2026-12-02', $q$Magpasya na Bago Dumating ang Panggigipit$q$, $q$Labinsiyam na taong gulang si Ephraim nang makuha niya ang una niyang tunay na trabaho bilang helper ng welder sa isang construction site sa lungsod. Maliit ang sahod, pero tuloy-tuloy, at napaiyak ang nanay niya sa probinsya nang ibalita niya ito.

Sa una niyang sahod, nagtipon ang crew sa likod ng bunkhouse dala ang isang kahon ng gin at isang plastik na palanggana ng pulutan. "Bagong salta!" sigaw ng isa. "Tagay ka!"

Nakapagpasya na si Ephraim habang nasa bus papuntang lungsod. Ilang taon niyang pinanood ang sarili niyang tatay na ubusin sa inuman ang kalahati ng pera ng pamilya. Hindi siya magsisimula sa landas na iyon. Kaya ngumiti siya at itinaas ang bote niya ng softdrink.

"Pass muna ako, Kuya. Pero thank you."

Nagtawanan ang mga lalaki. Tinukso siya ng ilan. Ilang linggo siyang tinawag ng isa na "Sister Ephraim." Hindi nakipagtalo si Ephraim at hindi rin nangaral. Patuloy lang siyang pumapasok nang maaga, naglilinis ng mga gamit, at nagtatanong sa mga senior welder.

Nagsimula rin siya ng isang maliit na bagay. Tuwing Lunes, naglalakad siya papunta sa panaderya bago sumikat ang araw at bumabalik na may dalang supot ng mainit na pandesal at isang malaking thermos ng kape para sa buong crew. "Para sa Monday blues," sabi niya.

Pagdating ng ikatlong buwan, wala nang tumatawag sa kanyang "Sister." Ang ilan sa mga batang helper ay hindi na sumasama sa inuman tuwing sahod at sumasabay na lang kay Ephraim sa karinderya, at iniipon ang natitira nilang sahod.

Isang araw, tinawag siya ng foreman na si Ronaldo. "May rush job sa ikatlong palapag. Kailangang perpekto ang mga steel frame. Kailangan ko ng taong malinaw ang isip at matatag ang kamay pagdating ng alas-siyete ng umaga." Huminto siya sandali. "Ikaw ang gusto ko."

Hindi nanginig kahit minsan ang mga kamay ni Ephraim nang umagang iyon. Matagal na niyang napagpasyahan kung sino ang gusto niyang maging.$q$, $q$Ang talata 8 ang nagpabago sa takbo ng buong kabanata: "Ngunit ipinasya ni Daniel na hindi niya dudungisan ang kanyang sarili sa pagkain o alak ng hari." Hindi na hinintay ni Daniel na nasa harap na niya ang plato. Inayos na niya ang bagay na ito sa kanyang puso noon pa man.

Bakit ang pagkain? Hindi sinasabi sa atin ang lahat ng dahilan. Malamang na kasama sa pagkain ng hari ang karneng hindi inihanda ayon sa kautusan ng Diyos at mga bahaging inialay sa mga diyos-diyosan. Ang pagkain sa hapag ng hari ay nangangahulugan ding pag-asa sa hari at pagpapahubog sa kanya. Tinanggap ni Daniel ang bagong wika at bagong pangalan, pero dito siya gumuhit ng hangganan. Mananatili sa Diyos ang pinakamalalim niyang katapatan.

Pansinin kung paano ito hinarap ni Daniel. Hindi siya naghimagsik, hindi nang-insulto, at hindi nagprotesta. Magalang siyang humingi ng pahintulot. Nang matakot ang opisyal, nag-alok si Daniel ng makatwirang pagsubok: sampung araw ng gulay at tubig. Pinadali niya para sa iba ang pumayag.

At pansinin kung sino ang kumikilos sa likod ng lahat: "Ipinagkaloob ng Diyos kay Daniel ang pabor at habag ng punong opisyal" (t. 9). Ginawa ni Daniel ang bahagi niya nang may tapang at paggalang, at binuksan ng Diyos ang pinto.

Pagkatapos ng sampung araw, mas malusog tingnan si Daniel at ang mga kaibigan niya kaysa sa lahat. Pinarangalan ng Diyos ang kanilang katapatan.

Karamihan sa ating mga pakikipag kompromiso ay hindi nangyayari sa malalaki at madadramang sandali. Nangyayari ito sa maliliit, kapag hindi tayo nakapagpasya nang maaga. Itinuturo sa atin ni Daniel na ayusin na ang ating mga paninindigan bago pa dumating ang panggigipit, at pagkatapos ay manindigan nang may kababaang-loob sa halip na kayabangan.$q$, $q$Itinuturo sa akin ng talatang ito na ang katapatan ay kadalasang pinagpapasyahan nang matagal bago pa dumating ang sandali ng pagsubok. Nagpasya muna si Daniel, at ang matatag na pusong iyon ang nagdala sa kanya. Napagtanto ko na marami sa mga pagkabigo ko ay nangyari dahil hindi talaga ako nakapagpasya nang maaga. Basta na lang akong sumabay sa agos ng karamihan.

Dapat kong hilingin sa Panginoon na ipakita sa akin ang mga bahagi ng buhay ko kung saan kailangan kong gumuhit ng malinaw na hangganan: ang mga palabas na pinapanood ko, ang mga biro na tinatawanan ko, ang mga shortcut na ginagawa ko sa trabaho, at ang mga gawing unti-unting naglalayo sa puso ko sa Kanya. Kapag ipinakita na Niya, sisikapin kong magpasya ngayon, sa katahimikan, sa halip na hintayin pa ang panggigipit.

Hinahamon din ako ng paraan ng paninindigan ni Daniel. Magalang siya, malikhain, at magandang-loob. Hindi niya itinuring na kaaway ang opisyal. Dahil sa kanyang halimbawa, sisikapin kong panghawakan ang aking mga paninindigan nang hindi minamaliit ang iba, at maghanap ng matatalinong paraan para parangalan ang Diyos habang nagpapakita rin ng kabaitan sa mga tao sa paligid ko.

Dahil alam kong binigyan ng Diyos ng pabor si Daniel, makapagtitiwala rin ako na mauuna Siya sa akin. Ang bahagi ko ay maging tapat. Ang bahagi Niya ay magbukas ng mga pinto.$q$, $q$Panginoon, bigyan po Ninyo ako ng pusong matatag na nakatuon sa Inyo bago pa dumating ang panggigipit. Ipakita po Ninyo kung saan ako napapaanod at kung saan ko kailangang gumuhit ng malinaw na hangganan. Tulungan po Ninyo akong manindigan nang may tapang, pero may kabaitan at paggalang din, para makita ng mga tao ang Inyong biyaya sa akin at hindi ang kayabangan. Kapag pakiramdam ko'y nag-iisa ako sa paggawa ng tama, ipaalala po Ninyo na kumikilos Kayo sa likod ng lahat, nagbibigay ng pabor at nagbubukas ng mga pinto. Nais ko po Kayong parangalan sa maliliit na pagpili sa bawat araw. Sa pangalan ni Jesus, amen.$q$, NULL),
  (DATE '2026-12-03', $q$Nakatayo Pa Rin Kahit Wala Na ang mga Hari$q$, $q$Sa huling araw ng kanyang trabaho, dumating si Teodoro sa paaralan nang alas-singko ng umaga, gaya ng ginagawa niya sa loob ng tatlumpu't limang taon. Binuksan niya ang gate, nagwalis sa quadrangle, at tiningnan ang mga gripo sa mga CR. Pagkatapos, umupo siya sa bangko sa tabi ng flagpole at hinintay ang bell.

Utility man na ng paaralan si Teodoro mula pa noong dalawampu't apat na taong gulang siya. Sa panahong iyon, pitong principal na ang pinagsilbihan niya. May mga mahigpit, may mababait, at may isa pang halos hindi siya kinakausap. May mga gusaling naidagdag at may mga giniba. Dalawang beses nang nagpalit ng kulay ang uniporme. Sa kabila ng lahat, ganoon pa rin ang paraan ng paggawa ni Teodoro: maingat, masaya, at nasa oras.

Patuloy rin siyang gumagawa ng maliliit na bagay na walang nag-uutos sa kanya. Inaayos niya ang mga sirang upuan bago pa may magreklamo. May kahon siya ng mga perdible at ekstrang butones para sa mga estudyanteng napunit ang uniporme. Alam niya kung sinong mga bata ang pumapasok nang gutom, at tahimik niyang ibinabahagi sa kanila ang kanyang baon.

Nang hapong iyon, sinorpresa siya ng mga guro ng isang programa sa covered court. Akala ni Teodoro ay sandali lang ito. Pero isa-isang tumayo ang mga dating estudyante. Ang isa ay guro na ngayon sa parehong paaralan. Ang isa ay engineer. Ang isa pa ay pulis. Bawat isa ay may kuwento tungkol kay Teodoro: isang naayos na bisikleta, isang salitang nagpalakas ng loob, isang pandesal sa isang gutom na umaga.

Ang kasalukuyang principal, si Mrs. Villareal, ang huling humawak ng mikropono. "Dumarating at umaalis ang mga principal," nakangiti niyang sabi. "Pito na kaming naupo sa opisinang iyon. Pero iisa lang ang Teodoro ng paaralang ito."

Tumingin si Teodoro sa magagaspang niyang mga kamay at umiling. "Ginawa ko lang po ang nasa harap ko," sabi niya. "Araw-araw."$q$, $q$Pagkatapos ng sampung araw na pagsubok, lumaktaw ang kuwento ng tatlong taon. Natapos ni Daniel at ng mga kaibigan niya ang kanilang pagsasanay, at ang hari mismo ang kumapanayam sa kanila. Natuklasan niyang "sampung ulit na mas magaling" sila kaysa sa lahat ng salamangkero at engkantador sa kanyang kaharian (t. 20).

Ngunit huwag kalimutan kung saan nagmula ang kanilang kahusayan : "Sa apat na binatang ito, nagbigay ang Diyos ng kaalaman at pang-unawa" (t. 17). Oo, nag-aral sila nang husto. Mabigat ang edukasyon sa Babilonia. Pero ang kanilang karunungan ay sa huli'y regalo mula sa Diyos. Ang katapatan sa maliliit na bagay, tulad ng pagtanggi sa pagkain ng hari, ay sinundan ng pagpapala ng Diyos sa malalaking bagay.

Hindi ito nangangahulugang bawat tapat na mananampalataya ay maitataas sa posisyon o pupurihin. Pero nangangahulugan ito na nakikita ng Diyos, at kaya Niyang ihanda ang Kanyang bayan para sa anumang gawaing ibibigay Niya sa kanila. Ang isang Kristiyano ay maaaring maging banal at mahusay nang sabay. Sa katunayan, dapat ganoon tayo. Ang ating trabaho ay isa sa mga paraan ng pagpaparangal natin sa Diyos sa mundong hindi nakakakilala sa Kanya.

Pagkatapos ay may isang tahimik pero makapangyarihang linya: "At nanatili roon si Daniel hanggang sa unang taon ni Haring Ciro" (t. 21). Mga pitumpung taon iyon. Mamamatay si Nebuchadnezzar. Ang Babilonia mismo ay babagsak sa mga Medo at Persiano. May mga haring babangon at mawawala. Pero naroon pa rin si Daniel, tapat pa rin, naglilingkod pa rin.

Iyan ang tunay na tagumpay ng kabanata 1. Sinikap ng Babilonia na lamunin si Daniel. Sa halip, si Daniel ang nagtagal nang higit sa Babilonia. Ang mga kahariang mukhang hindi matatalo ngayon ay lilipas din. Pero ang buhay na nakaangkla sa Diyos ay mananatili.$q$, $q$Itinuturo sa akin ng talatang ito na ang Diyos ang tunay na pinagmumulan ng aking mga kakayahan. Bawat kasanayan, bawat pang-unawa, at bawat pagkakataong mayroon ako ay regalo mula sa Kanyang kamay. Nagpapakumbaba ito sa akin, dahil natutukso akong angkinin ang papuri sa mga naabot ko. Pinalalakas din nito ang loob ko, dahil ang ibinibigay ng Diyos ay kaya rin Niyang paramihin.

Hinahamon akong maging mahusay sa aking trabaho, hindi para humanga ang mga tao, kundi para parangalan ang Panginoon. Nagwawalis man ako ng sahig, nagluluto, nagtuturo sa mga bata, nagmamaneho, o nag-aalaga ng pamilya, magagawa ko ito nang buong puso bilang pagsamba. Dahil sa halimbawa ni Daniel, titigil na ako sa pagturing sa mga karaniwan kong gawain na maliit o walang halaga.

Naaantig din ako sa mga salitang "nanatili si Daniel." Hindi napapatunayan ang katapatan sa isang linggo o isang buwan. Napapatunayan ito sa loob ng maraming taon, sa gitna ng mga pagbabagong hindi ko pinili at sa mga lider na hindi ko hinalal. Dahil alam kong lumilipas ang mga kaharian at mga panahon, dapat ko nang itigil ang paglalagay ng aking seguridad sa mga tao at sistema sa paligid ko.

Sisikapin kong maging mananampalatayang nakatayo pa rin, naglilingkod pa rin, at patuloy pa ring nagtitiwala sa Diyos kahit matagal nang lumipas ang ingay ng kasalukuyan.$q$, $q$Tapat na Diyos, salamat po sa bawat regalo at kakayahang ibinigay Ninyo sa akin. Patawarin po Ninyo ako sa mga pagkakataong inangkin ko ang papuri sa mga bagay na nagmula sa Inyong kamay. Tulungan po Ninyo akong gawin ang aking trabaho nang may kahusayan at kagalakan, bilang pagsamba sa Inyo. Kapag nagbabago ang mga panahon at dumarating at umaalis ang mga tao, panatilihin po Ninyo akong matatag at tapat. Nawa'y magtagal ang buhay ko nang higit sa mga lumilipas na bagay ng mundong ito dahil nakaugat ito sa Inyo. Bigyan po Ninyo ako ng pagtitiis para patuloy na maglingkod sa Inyo, araw-araw, taon-taon. Sa pangalan ni Jesus, amen.$q$, NULL),
  (DATE '2026-12-04', $q$Kapag Walang Sinuman sa Lupa ang Makagagawa$q$, $q$Nagmamaneho si Rodel ng pedicab sa labas ng palengke mula alas-sais ng umaga hanggang hatinggabi. Sa magandang araw, nakakauwi siya ng apat na raang piso pagkatapos magbayad ng boundary. Sa masamang araw, halos wala siyang naiuuwi.

Hindi siya kailanman naging taong humihingi ng tulong kaninuman. May pride siya, may sigarilyo, at tuwing Sabado't Linggo, may bote. "Bahala na" ang sagot niya sa bawat problema.

Pagkatapos, bigla na lang bumagsak habang naglalaro ang anim na taong gulang niyang anak na si Kristine. Sinabi ng doktor sa provincial hospital na may butas sa puso ang bata. Kailangan niyang maoperahan sa Maynila. Ang tantiyang gastos ay higit pa sa kikitain niya sa loob ng sampung taon.

Sinubukan ni Rodel ang lahat. Nangutang siya sa mga pinsan niya hanggang hindi na sila sumasagot. Pumunta siya sa isang nagpapautang ng five-six at umuwing halos pamasahe lang sa bus ang dala. Pumila siya sa mga opisina para humingi ng tulong at pinabalik siya sa susunod na buwan. Gabi-gabi, nakaupo siya sa baitang sa labas ng inuupahan nilang kuwarto, naninigarilyo, nakatulala.

"Pare, wala na talagang magagawa," sabi ng isang kapwa drayber. "Walang makakatulong sa 'yo sa ganyang kalaking halaga."

Ang kapitbahay niyang si Rosario, isang biyudang nagtitinda ng kakanin, ang kumatok sa pinto niya isang gabi. "Rodel, puwede ko bang ipanalangin si Kristine?" Muntik na siyang tumanggi. Sa halip, tumango siya.

Nagsimulang manalangin at dumalaw ang maliit na simbahan ni Rosario. Tinulungan siya ng isa sa mga miyembro, isang nurse, na mag-apply sa isang foundation para sa mga batang may sakit sa puso na hindi pa niya naririnig kailanman. Inihatid naman siya ng isa pa sa Maynila nang libre.

Naoperahan si Kristine noong Marso. Makalipas ang ilang buwan, nakaupo si Rodel sa pinakahuling hanay ng simbahan ni Rosario, hawak ang kamay ng kanyang anak. Narating na niya ang dulo ng lahat ng kaya niyang gawin. Doon niya sa wakas natagpuan ang Isang may kakayahan.$q$, $q$Nagsisimula ang kabanata 2 sa pinakamakapangyarihang tao sa mundo na hindi makatulog. Nanaginip si Nebuchadnezzar ng isang bagay na labis na bumabagabag sa kanya. Kaya ipinatawag niya ang kanyang mga eksperto: mga salamangkero, engkantador, manggagaway, at astrologo. Sila ang pinakamatatalinong isip ng Babilonia, ang mga taong nilalapitan ng lahat para sa kasagutan.

Pero nagbigay ang hari ng nakagugulat na utos. Kailangan nilang sabihin sa kanya hindi lang ang kahulugan ng panaginip, kundi ang mismong panaginip. Kung hindi nila kaya, papatayin sila at wawasakin ang kanilang mga bahay.

Bakit ganoon kabigat ang hiling? Mukhang hinala ng hari na manloloko ang kanyang mga tagapayo. Kahit sino ay puwedeng mag-imbento ng interpretasyon. Pero ang tanging may tunay na access sa kaalaman ng Diyos ang makapagsasabi sa kanya kung ano talaga ang napanaginipan niya.

Nataranta ang mga eksperto. Ang sagot nila sa talata 10–11 ay isa sa pinaka tapat na pag-amin sa buong aklat: "Walang sinuman sa lupa ang makakagawa ng hinihiling ng hari... walang makapagsasabi nito sa kanya maliban sa mga diyos, na ang tahanan ay wala sa piling ng mga tao."

Nang hindi nila namamalayan, nasabi nila ang mismong punto ng kabanata. May hangganan ang karunungan ng tao. May mga problemang hindi kayang lutasin ng sinumang eksperto, ng anumang halaga ng pera, o ng anumang kapangyarihan sa lupa. Ang hindi nila alam, ang tunay na Diyos ay hindi nananatiling malayo. Siya ay Diyos na naghahayag at lumalapit sa Kanyang bayan.

Kumalat ang galit ng hari, at umabot ang hatol na kamatayan pati kina Daniel at sa kanyang mga kaibigan, na hindi naman ipinatawag. Minsan, naiipit tayo sa krisis na hindi naman tayo ang may gawa.

Kapag narating mo na ang dulo ng mga kasagutan ng tao, hindi pa iyon ang dulo ng pag-asa. Naroon ka sa lugar kung saan nagsisimulang ipakita ng Diyos ang Kanyang kaluwalhatian.$q$, $q$Itinuturo sa akin ng talatang ito na may mga problema sa buhay na walang sinuman sa lupa ang makalulutas. Inamin ito ng pinakamatatalinong tao sa Babilonia, at kailangan ko rin itong aminin. Ang ilan sa mga pasanin ko ay talagang masyadong malaki para sa aking lakas, ipon, o mga koneksyon.

Inaamin ko na madalas akong tumatakbo sa lahat ng tao at bagay bago ako tumakbo sa Diyos. Tumatawag ako sa mga kaibigan, naghahanap online, at gumagawa ng mga plano habang natataranta. Ang panalangin ay nagiging huling paraan ko sa halip na unang tugon. Dahil alam kong hindi malayo ang Diyos tulad ng mga diyos ng Babilonia, dapat kong dalhin muna sa Kanya ang mga imposibleng sitwasyon ko.

Pinaaalala rin sa akin na minsan naiipit ako sa mga krisis na hindi ko ginawa, gaya ni Daniel na nadamay sa utos ng hari. Kapag nangyari iyon, hindi ko kailangang maging mapait o matakot. Ang Diyos na kasama ni Daniel ay kasama ko rin.

Dahil dito, sisikapin kong pangalanan sa harap ng Panginoon ngayon ang mga "imposibleng" sitwasyon ko. Ibibigay ko ang mga ito sa Kanya nang tapat. Magmamasid din ako sa paligid ko para sa isang taong naubusan na ng kasagutan, at handa akong kumatok sa kanyang pinto at mag-alok na ipanalangin siya.$q$, $q$Panginoon, alam po Ninyo ang mga problema sa buhay ko na walang sinuman sa lupa ang makalulutas. Dinadala ko po ang mga ito sa Inyo ngayon. Patawarin po Ninyo ako sa pagtakbo ko muna sa lahat ng iba at sa huli na lang lumalapit sa Inyo. Salamat po na hindi Kayo malayong Diyos kundi Isang lumalapit at naghahayag ng Inyong sarili sa mga naghahanap sa Inyo. Kapag pakiramdam ko'y nakakulong ako sa mga kalagayang hindi ko pinili, tulungan po Ninyo akong magtiwala na Kayo pa rin ang may hawak ng lahat. Gamitin po Ninyo ako para magdala ng pag-asa sa isang taong naubusan na ng kasagutan. Sa pangalan ni Jesus, amen.$q$, NULL),
  (DATE '2026-12-05', $q$Bago Ka Mataranta, Tawagan Mo muna ang Iyong mga Kaibigan$q$, $q$Dumating ang abiso isang Miyerkules ng hapon. Tatlong araw na lang ang maliit na furniture shop ni Leonardo para ayusin ang kanyang electrical wiring at mga fire exit, o ipasasara ito ng lungsod.

Dalawampung taon nang itinayo ni Leonardo ang shop. Gumagawa siya ng mga mesa, aparador, at kama para sa mga pamilya sa buong bayan. Imposible ang tatlong araw. Ang una niyang naisip ay sigawan ang inspector, isang binatang nagngangalang Arvin na mukhang halos humihingi pa ng paumanhin.

Sa halip, huminga nang malalim si Leonardo. "Sir, hindi po ako nakikipagtalo. Pero puwede n'yo po bang ipaliwanag sa akin kung ano talaga ang kailangang ayusin? At kung gagawin namin nang tama, puwede n'yo po ba akong bigyan hanggang Sabado?"

Napakurap si Arvin. Sinisigawan siya ng karamihan sa mga may-ari ng shop. Umupo siya at isa-isang ipinaliwanag kay Leonardo ang listahan. "Sabado," sabi niya sa wakas. "Ako mismo ang babalik."

Nang gabing iyon, tinawagan ni Leonardo ang tatlong lalaki: sina Joel, Alfredo, at Benjie. Nagsimula silang lahat bilang mga apprentice niya maraming taon na ang nakalipas. Ngayon, may kanya-kanya na silang shop.

"Kailangan ko ng tulong," simpleng sabi niya. "At hindi ko kayo kayang bayaran nang malaki."

Dumating pa rin sila. Nagsama si Joel ng kaibigan niyang electrician. Nagdala si Alfredo ng mga gamit. Nagdala naman si Benjie ng pansit na luto ng asawa niya at isang malaking kaldero ng kanin. Tatlong gabi silang nagtrabaho nang magkaagapay, nagtatawanan, pinagpapawisan, at nagkukuwentuhan tungkol sa mga nakaraang panahon.

Noong Sabado ng umaga, nilibot ni Arvin ang shop dala ang kanyang clipboard. Tiningnan niya ang bawat saksakan at bawat exit. Pagkatapos, pinirmahan niya ang papel at kinamayan si Leonardo.

Nang umalis siya, hindi agad nagdiwang si Leonardo. Tinipon niya ang tatlong lalaki, tiningnan ang bawat isa, at sinabing, "Bago ang lahat, salamat. Hindi ko ito kakayanin nang mag-isa."

Nang gabing iyon, sumulat siya ng tatlong thank-you note at isa-isang iniabot sa kamay ng bawat isa.$q$, $q$Nang dumating ang mga berdugo para kay Daniel, hindi siya nataranta. Sinasabi ng talata 14 na siya ay "sumagot nang may karunungan at pag-iingat." Nagtanong siya nang mahinahon kay Arioc, ang kumander: "Bakit napakabigat ng utos ng hari?" Pagkatapos, pumunta siya sa hari at humingi ng panahon. Ang parehong haring kaaakusa lang sa kanyang mga tagapayo na nagpapatagal lang ng oras ay pumayag ngayon sa hiling ni Daniel. Kumikilos na ang Diyos.

Pagkatapos, umuwi si Daniel at tinawag ang kanyang mga kaibigan. Hindi hiningi kina Hananias, Misael, at Azarias na lutasin ang problema. Hiningi niya sa kanila na manalangin, na "humingi ng awa sa Diyos ng langit" (t. 18). Alam ni Daniel na ang bagay na ito ay Diyos lang ang makahaharap, at alam din niyang hindi niya ito dapat harapin nang mag-isa.

Sumagot ang Diyos nang gabing iyon. At tingnan ang unang tugon ni Daniel: bago tumakbo sa hari at bago iligtas ang sariling buhay, sumamba muna siya. Ang kanyang panalangin sa talata 20–23 ay isa sa pinakamaganda sa buong Kasulatan. Ang karunungan at kapangyarihan ay sa Diyos. Siya ang "nagbabago ng mga panahon at kapanahunan; nag-aalis Siya ng mga hari at naglalagay ng mga hari." Siya ang "naghahayag ng malalalim at natatagong bagay."

Sinabi ng mga pantas ng Babilonia na mga diyos lang ang makapaghahayag ng panaginip. Ipinapakita sa atin ni Daniel na iyan mismo ang ginagawa ng Diyos ng langit.

Nagbibigay ang talatang ito ng simpleng huwaran para sa panahon ng krisis. Manatiling mahinahon at magalang. Hingin ang kailangan mo. Tipunin ang mga kaibigang mananampalataya para manalangin. At kapag sumagot ang Diyos, huminto at magpasalamat muna sa Kanya bago magpatuloy. Magkasama ang panalangin at papuri.$q$, $q$Itinuturo sa akin ng talatang ito na ang paraan ng pagtugon ko sa krisis ay nagpapakita kung saan talaga nakalagay ang aking tiwala. Kamatayan ang nakaharap kay Daniel, pero nagsalita siya nang mahinahon at may karunungan. Inaamin ko na kapag dumarating ang problema, ang una kong reaksyon ay madalas na takot, galit, o masasakit na salita. Dapat kong hilingin sa Panginoon na bigyan ako ng matatag na espiritu ni Daniel, para tumugon ako nang may karunungan at pag-iingat sa halip na pagkataranta.

Hinahamon din ako ng mga pagkakaibigan ni Daniel. May mga taong matatawagan siya kahit hatinggabi para manalangin kasama niya. Mayroon ba akong ganoong mga kaibigan? Ganoon bang kaibigan ako sa iba? Sisikapin kong magtayo ng mas malalim at nananalanging pagkakaibigan sa aking simbahan at maliit na grupo, hindi lang para sa sarili ko kundi para makasama ko rin ang iba sa kanilang mahihirap na panahon.

Dahil alam kong pinuri muna ni Daniel ang Diyos bago siya gumawa ng anuman, gusto kong maging mas mabilis magpasalamat. Madalas, natatanggap ko ang mga sagot ng Diyos at nagmamadali na akong magpatuloy, nakakalimutang sumamba.

Ngayong linggo, papangalanan ko ang isang panalanging kamakailan lang sinagot ng Diyos, at pasasalamatan ko Siya rito nang malakas. Lalapit din ako sa isang kaibigan at itatanong, "Paano kita maipapanalangin?"$q$, $q$Diyos ng langit, sa Inyo po ang karunungan at kapangyarihan. Binabago po Ninyo ang mga panahon at kapanahunan, at alam N'yo ang nasa kadiliman. Kapag dumarating ang problema, bigyan po Ninyo ako ng mahinahon at marunong na puso sa halip na pagkataranta. Salamat po sa mga kaibigang ibinigay Ninyo sa akin na kasama kong nananalangin. Gawin po Ninyo akong tapat na prayer partner ng iba. At kapag sumasagot Kayo, tulungan po Ninyo akong hindi makalimot na huminto at purihin muna Kayo. Sa Inyo, O Diyos, ang aking pasasalamat at papuri, sapagkat nakikinig Kayo at sumasagot. Sa pangalan ni Jesus, amen.$q$, $q$Ngayong linggo, sinimulan natin ang aklat ng Daniel at nakilala ang apat na binatang malayo sa kanilang tahanan. Noong Martes, nakita nating bumagsak ang Jerusalem at binigyan ng mga bagong pangalan si Daniel at ang kanyang mga kaibigan, pero ang Panginoon pa rin ang may hawak ng lahat. Noong Miyerkules, ipinasya ni Daniel na hindi niya dudungisan ang kanyang sarili, at nanindigan siya nang may tapang at paggalang. Noong Huwebes, natutunan natin na binigyan ng Diyos ng karunungan ang mga binatang ito at nanatiling tapat si Daniel kahit maraming hari na ang dumating at lumipas. Noong Biyernes, inamin ng mga eksperto ng Babilonia na walang sinuman sa lupa ang makatutugon sa imposibleng hiling ng hari. At ngayong araw, hinarap ni Daniel ang krisis sa pamamagitan ng mahinahong salita, mga kaibigang nananalangin, at taos-pusong papuri sa Diyos na naghahayag ng mga hiwaga.

Sa susunod na linggo, haharap si Daniel sa hari at ihahayag ang dakilang panaginip tungkol sa isang rebulto at isang batong nagiging kaharian. Pagkatapos, makikilala natin ang isang gintong imahe, tatlong binatang tumangging yumukod, at isang naglalagablab na pugon na may ikaapat na Lalaking naglalakad sa gitna ng apoy. 🏁$q$),
  (DATE '2026-12-07', $q$Hindi Po Ako 'Yon$q$, $q$Walong buwan pa lang nagtatrabaho si Mylene sa maliit na botika malapit sa district hospital nang mangyari ito.

Iniabot sa kanya ng isang mukhang pagod na batang ama ang dalawang reseta mula sa dalawang magkaibang doktor. Ang isa ay para sa impeksyon sa tainga ng kanyang anak. Ang isa naman ay para sa seizure condition na ipinagamot ng bata maraming taon na ang nakalipas. Dalawang beses itong binasa ni Mylene. May bumabagabag sa kanya sa pagsasama ng dalawang gamot.

Naalala niya ang isang aral noong una niyang linggo. Pinakopya sa kanya ni Mrs. Domingo, ang pharmacist na may-ari ng botika, ang isang mahabang listahan ng mga mapanganib na kombinasyon ng gamot sa isang maliit na kuwaderno. "Hindi mo matatandaan ang lahat," sabi niya. "Kaya isulat mo, at tingnan mo tuwing may reseta."

Inilabas ni Mylene ang kuwaderno. Naroon nga. Ang dalawang gamot kapag pinagsama ay maaaring magdulot ng malubhang reaksyon sa isang bata.

Tinawag niya si Mrs. Domingo, na agad itong kinumpirma at tinawagan ang doktor. Sa loob ng isang oras, napalitan ang reseta. Paulit-ulit na kinamayan ng batang ama si Mylene, at sinabi. "Salamat, nailigtas mo ang buhay ng anak ko,".

Makalipas ang isang linggo, tumawag ang isang lokal na programa sa radyo para kapanayamin ang "alertong pharmacy assistant." Kinabahan si Mylene pero siya ay pumayag naman.

"Paano mo nahuli ang pagkakamali?" tanong ng announcer. "Siguro napakatalino mo."

Natawa si Mylene. "Hindi po, sir. Hindi po ako 'yon. Tinuruan po ako ng amo ko na isulat ang lahat at tingnan tuwing may reseta. Binuksan ko lang po ang kuwaderno. Siya po ang nagsiguro na naroon na ang sagot."

Nakikinig si Mrs. Domingo sa maliit na radyo sa likod ng counter. Nagkunwari siyang abala sa pagbibilang ng mga tableta, pero nakita ni Mylene na pinunasan niya ang kanyang mga mata gamit ang likod ng kanyang kamay.

Mula noon, si Mylene na ang pinagsanay ni Mrs. Domingo sa bawat bagong assistant na pumapasok sa botika.$q$, $q$Pumasok ngayon si Daniel sa silid ng trono dala ang sagot na ibinigay sa kanya ng Diyos. Pansinin ang una niyang inalala: "Huwag ninyong patayin ang mga pantas ng Babilonia!" (t. 24). Mga paganong salamangkero ang mga ito, mga lalaking bumigo sa hari. Pero ipinakiusap ni Daniel ang kanilang buhay. Ang bayan ng Diyos ay dapat maging pagpapala kahit sa mga hindi kapareho nila ng pananampalataya.

Dali-daling ipinasok ni Arioc si Daniel at inangkin ang kaunting papuri para sa sarili: "Nakatagpo ako ng isang lalaki" (t. 25). Pero kabaligtaran ang ginawa ni Daniel. Nang tanungin siya ng hari kung kaya niyang ihayag ang panaginip, malinaw na sinabi ni Daniel na walang ekspertong tao ang makagagawa nito. "Ngunit may Diyos sa langit na naghahayag ng mga hiwaga" (t. 28). Pagkatapos ay idinagdag niya, "Ang hiwagang ito ay inihayag sa akin, hindi dahil mayroon akong higit na karunungan kaysa sa sinumang taong nabubuhay" (t. 30).

Napakagandang pagkakataon sana iyon para magmalaki! Kayang itayo ni Daniel ang kanyang pangalan sa isang iglap. Sa halip, ibinalik niya ang lahat ng papuri sa Diyos.

Pagkatapos ay inilarawan niya ang panaginip: isang napakalaki at nakakasilaw na rebulto na yari sa ginto, pilak, tanso, bakal, at putik. Kahanga-hanga man ito, nakatayo ito sa mahihinang paa. Isang batong "tinapyas, ngunit hindi ng kamay ng tao" ang tumama sa mga paang iyon, at gumuho ang buong rebulto at naging alikabok na tinangay ng hangin. Lumaki ang bato at naging bundok na pumuno sa buong lupa.

Bukas, makikita natin ang kahulugan nito. Sa ngayon, panghawakan ito: ang pinakamahalagang bagay tungkol sa bato ay hindi ito tinapyas ng kamay ng tao. Ginagawa ng Diyos ang Kanyang pinakadakilang gawain sa mga paraang walang sinuman ang makaaangkin ng papuri. Ang trabaho natin, tulad ni Daniel, ay siguraduhing sa Kanya mapupunta ang kaluwalhatian.$q$, $q$Itinuturo sa akin ng talatang ito na bawat mabuting bagay na maiaalok ko ay nagmumula sa Diyos. Nakatayo si Daniel sa harap ng pinakamakapangyarihang tao sa mundo dala ang sagot na gustong malaman ng lahat, at ang unang lumabas sa bibig niya ay tungkol sa Diyos, hindi sa sarili niya. Inaamin ko na madalas ay medyo labis kong ikinasisiya ang papuri ng tao. Gusto kong makilala ako bilang yung may alam, yung nag-aayos, o ang nagligtas sa sitwasyon.

Dahil sa halimbawa ni Daniel, sisikapin kong ibigay ang papuri sa tunay na may-ari nito. Kapag pinupuri ako, ituturo ko ito pabalik sa Diyos, at sa mga taong ginamit Niya para hubugin ako: mga magulang, guro, mentor, at kaibigan.

Hinahamon din ako ng malasakit ni Daniel sa mga pantas na nabigo. Hindi niya sila mga kaibigan o kapwa mananampalataya, pero ipinakiusap niya ang kanilang buhay. Dapat kong hilingin sa Panginoon na bigyan ako ng parehong kabaitan sa mga taong iba sa akin o bumigo sa akin.

Dahil alam kong ginagawa ng Diyos ang Kanyang pinakadakilang gawain at "hindi ng kamay ng tao," titigil na ako sa pagsisikap na maging bida sa sarili kong kuwento. Ngayong linggo, maghahanap ako ng pagkakataong hayagang parangalan ang Diyos kapag may nagpapasalamat sa akin.$q$, $q$Diyos sa langit, Kayo po ang Tagapaghayag ng mga Hiwaga, at bawat kaunting karunungang mayroon ako ay galing sa Inyo. Patawarin po Ninyo ako sa mga pagkakataong tahimik kong inangkin ang kaluwalhatiang para sa Inyo. Turuan po Ninyo akong ituro ang mga tao sa Inyo tuwing pinupuri nila ako. Bigyan po Ninyo ako ng pusong may malasakit kahit sa mga hindi pa nakakakilala sa Inyo, at gawin po Ninyo akong pagpapala sa kanila. Nawa'y maging tulad ng kay Daniel ang aking buhay, na nagpapakita sa mundo na may Diyos sa langit na nagsasalita pa rin at nagliligtas pa rin. Sa pangalan ni Jesus, amen.$q$, NULL),
  (DATE '2026-12-16', $q$Sino ang Gumawa Nito?$q$, $q$Sa edad na dalawampu't anim, si Jayson ang pinakapinag-uusapang online seller sa kanilang bayan. Nagbebenta siya ng mga gadget at accessories sa pamamagitan ng live stream, at sa magandang gabi ay mas malaki ang kinikita niya kaysa sa kinikita ng kanyang tatay sa isang buwan bilang tricycle driver.

Bumili siya ng bagong kotse, malaking TV para sa kanyang mga magulang, at mamahaling sapatos para sa sarili. Sa kanyang mga live stream, mahilig niyang sabihin, "Self-made 'to, mga kaibigan! Walang tumulong sa akin. Hard work lang!"

Ang hindi niya sinasabi ay madalas siyang nagbebenta ng mga pekeng item bilang orihinal. Ilang buwan niyang inaantala ang pagbabayad sa kanyang mga supplier. Nang humingi ng dagdag-sahod ang nakababata niyang pinsan na nagbabalot ng mga order para sa kanya, tumawa si Jayson at sinabing, "Magpasalamat ka na lang at may trabaho ka."

Pagkatapos ay gumuho ang lahat sa loob lang ng isang buwan. Nag-post ang isang customer ng video na naglalantad sa kanyang mga pekeng produkto. Nag-viral ito. Na-ban ang kanyang online store. Dumating ang mga supplier para maningil, at binawi ang kotse. Sa loob lamang ng kalahating taon, nagsasalansan na si Jayson ng mga kahon bilang warehouse helper sa minimum na sahod.

Matagal siyang nagalit. Hanggang, isang gabi, habang nakaupong mag-isa sa loading dock ng bodega matapos mag-double shift, tumingala siya sa mga bituin at humagulgol. "Wala akong itinayo," bulong niya. "Kumuha lang ako."

Nang sumunod na Linggo, sumama siya sa kanyang pinsan sa isang maliit na simbahang nagtitipon sa isang inuupahang puwesto sa itaas ng isang panaderya. Umupo siya sa likod. Nagsalita ang pastor tungkol sa Diyos na nagpapakumbaba sa mga mapagmataas pero nagbibigay ng biyaya sa mga mapagpakumbaba.

Makalipas ang dalawang taon, nagsimula ulit magbenta si Jayson, ngayon ay dahan-dahan, tapat, at may resibo. Sa una niyang live stream, tumingin siya sa camera at sinabing, "Bago ang lahat, gusto kong ikuwento sa inyo ang ginawa ng Diyos sa buhay ko."$q$, $q$Binigyan ng Diyos si Nebuchadnezzar ng isang buong taon para magbago. Binalaan siya ni Daniel at binigyan ng daan palabas. Pero walang nagbago.

Hanggang isang gabi, naglalakad ang hari sa bubungan ng kanyang palasyo, tinatanaw ang dakilang lungsod. Isa ang Babilonia sa mga kamangha-manghang lugar ng sinaunang mundo, may naglalakihang pader, magagandang hardin, at engrandeng mga gusali. Punô ng kayabangan, sinabi niya, "Hindi ba ito ang dakilang Babilonia, na ako mismo ang nagtayo sa lakas ng aking kapangyarihan... at para sa kaluwalhatian ng aking karangalan?" (t. 30).

Tingnan ang dami ng "ako" at "aking" sa pangungusap na iyon. Walang puwang para sa Diyos.

"Habang nasa bibig pa ng hari ang mga salita," kumilos ang Diyos. Nawala sa sarili niyang isip ang pinakamakapangyarihang tao sa mundo at namuhay na parang mabangis na hayop. Kumain siya ng damo. Humaba ang kanyang buhok at naging parang kuko ng ibon ang kanyang mga kuko. Pinaniwala siya ng kayabangan na isa siyang diyos, at ipinakita ng Diyos sa kanya na kung wala ang Kanyang awa, mas mababa pa siya sa tao.

Ngunit nanatili ang tuod. "Sa pagtatapos ng mga araw na iyon, ako, si Nebuchadnezzar, ay tumingala sa langit, at naibalik ang aking katinuan" (t. 34). Sa sandaling tumingala siya, bumalik ang kanyang pag-iisip. Ang una niyang ginawa ay hindi ang agawin ang kanyang trono, kundi ang purihin ang Diyos.

Ang huli niyang mga salita ay ilan sa pinaka kahanga-hanga sa buong Bibliya: "Ngayon, ako, si Nebuchadnezzar, ay pumupuri at nagtataas at lumuluwalhati sa Hari ng langit... At kaya Niyang pakumbabain ang mga lumalakad nang may kayabangan" (t. 37).

Ang pagmamataas ay nagtutulak sa atin na hamakin ang iba. Nagsisimula ang kababaang-loob kapag tumitingala tayo sa langit. Doon matatagpuan ang katinuan, pagpapanumbalik, at tunay na kadakilaan.$q$, $q$Itinuturo sa akin ng talatang ito kung gaano kapanganib ang pagmamataas, lalo na kapag tahimik at kumportable ito. Hindi naman sumisigaw sa galit si Nebuchadnezzar. Hinahangaan lang niya ang sarili niyang tagumpay. Inaamin ko na minsan, tinitingnan ko ang mga naabot ko at tahimik kong inaangkin ang lahat ng papuri. Nakakalimutan ko ang Diyos na nagbigay sa akin ng hininga, kalusugan, mga pagkakataon, at mga taong tumulong sa aking daan.

Labis din akong namamangha sa pagtitiis ng Diyos. Binigyan Niya ang hari ng isang buong taon para magsisi. Dahil alam kong ang pagtitiis ng Diyos ay hindi pahintulot para patuloy na magkasala, hindi ko dapat ipagpaliban ang pagtalikod sa kayabangang ipinakita na Niya sa akin.

Pero pinakapinalalakas ng loob ko ang talata 34. Sa sandaling tumingala ang hari, nagbago ang lahat. Sisikapin kong tumingala nang mas madalas: simulan ang aking mga araw sa pasasalamat, tingnan ang aking mga pagpapala bilang mga regalo, at alalahanin na ang Diyos ang tunay na tagapagtayo ng anumang mabuti sa buhay ko.

Dahil kaya ng Diyos na pakumbabain ang mga mapagmataas, gusto kong ako na mismo ang magpakumbaba. Ngayong araw, pasasalamatan ko nang malakas ang Diyos sa tatlong bagay na kadalasang inaangkin ko ang papuri, at pasasalamatan ko ang isang taong tumulong sa akin para marating ko ang kinalalagyan ko.$q$, $q$Hari ng langit, totoo po ang lahat ng Inyong mga gawa at makatarungan ang lahat ng Inyong mga daan. Patawarin po Ninyo ako sa mga pagkakataong tiningnan ko ang buhay ko at sinabing, "Ako ang gumawa nito." Lahat ng mayroon ako ay galing sa Inyo. Pagpakumbabain po Ninyo ang aking puso bago pa Ninyo kailanganing pakumbabain ang mga kalagayan ko. Turuan po Ninyo akong tumingala sa Inyo araw-araw nang may pasasalamat at papuri. Salamat po sa pagpapanumbalik Ninyo sa mga bumabaling sa Inyo. Gawin po Ninyo akong buhay na patotoo na itinataas N'yo ang mga mapagpakumbaba at binibiyayaan ang lahat ng naghahanap sa Inyo. Sa pangalan ni Jesus, amen.$q$, NULL),
  (DATE '2026-12-17', $q$Ang Handaan Bago ang Bagyo$q$, $q$Nakataas na ang babala ng bagyo mula pa umaga. Nagpadala na ng mga text blast ang barangay. Dumaan sa mga kalye sa tabi ng ilog ang isang trak na may loudspeaker: "Mag-evacuate na po tayo! Tumataas na ang ilog!"

Pinagtawanan lang ito ni Kevin at ng kanyang mga kaibigan. "Taon-taon nilang sinasabi 'yan," sabi ni Kevin. "Wala namang nangyayari." Kakatanggap lang nila ng sahod mula sa construction site, at ilang linggo na nilang pinaplano ang inuman sa bahay ni Kevin sa tabi ng ilog. Hindi nila ito ika-cancel dahil lang sa kaunting ulan.

Kaya habang binubuhat ng mga pamilya ang kanilang mga bag at mga anak papunta sa covered court, nilakasan ng grupo ang videoke at binuksan ang unang kahon ng beer. Nang kumatok si Arnel, isang barangay volunteer, para balaan ulit sila, kinutya nila ito.

"Kuya Arnel, sali ka na! Relax ka lang!"

Umiling si Arnel. "Pakiusap. Isang metro ang itinaas ng tubig sa loob ng dalawang oras. Kahit lumipat man lang kayo sa main road."

Pinagsarhan nila siya ng pinto.

Pagsapit ng hatinggabi, nawalan ng kuryente. Pagsapit ng ala-una ng madaling-araw, bumubuhos na ang tubig sa ilalim ng pinto. Sa loob ng ilang minuto, umabot ito sa kanilang mga tuhod, pagkatapos ay sa kanilang baywang. Malakas ang agos sa labas. Nagsisigawan ang mga kaibigan ni Kevin. Nanginginig nang husto ang mga tuhod ni Kevin kaya halos hindi siya makatayo sa mesang inakyatan niya.

Pagkatapos ay narinig nila ito: ang tunog ng isang motor at isang flashlight na sumusuyod sa tubig. Si Arnel iyon, sakay ng isang rubber boat kasama ang dalawa pang volunteer.

"Kumapit kayo sa lubid!" sigaw ni Arnel.

Basa, nilalamig, at nanginginig, umakyat si Kevin sa bangka. Hindi niya matingnan si Arnel. Ang lalaking pinagtawanan niya ang tanging dumating.

Sa evacuation center, matagal na nakaupo si Kevin nang tahimik. Pagkatapos ay lumapit siya at tahimik na tinulungan si Arnel na isalansan ang mga relief goods.$q$, $q$Lumaktaw ang kwento ng kabanata 5 nang mahigit dalawampung taon. Wala na si Nebuchadnezzar, at si Belshazzar na ang naghahari sa Babilonia. Sinasabi sa atin ng kasaysayan na sa mismong gabing ito, nakakampo ang mga hukbo ng mga Medo at Persiano sa labas ng mga pader ng lungsod. Nasa panganib ang Babilonia. At ano ang ginawa ng hari? Nagdaos siya ng handaan para sa isang libong maharlika.

Pagkatapos, "habang lasing sa alak," gumawa siya ng isang kakilakilabot na desisyon. Iniutos niyang dalhin ang mga banal na kopang ginto at pilak na kinuha mula sa templo ng Diyos sa Jerusalem. Uminom sila ng kanyang mga panauhin mula sa mga ito habang pinupuri ang "mga diyos na ginto at pilak, tanso at bakal, kahoy at bato" (t. 4). Sinadya nitong kutyain ang buhay na Diyos.

Sa mismong sandaling iyon, lumitaw ang mga daliri ng isang kamay ng tao at sumulat sa pader. Ang hari, na napakayabang sa ilang sandali lang ang nakalipas, ay namutla. "Nanlambot ang kanyang mga balakang at nag-umpugan ang kanyang mga tuhod" (t. 6). Walang makabasa sa sulat.

Pagkatapos ay pumasok ang reyna, malamang ang inang reyna. Naalala niya ang isang lalaki mula sa panahon ni Nebuchadnezzar, isang taong may "pambihirang espiritu" na kayang "lutasin ang mahihirap na problema." Nakalimutan na si Daniel ng bagong hari, pero hindi ng Diyos.

Nagbababala sa atin ang talatang ito tungkol sa dalawang panganib. Ang una ay ang pabayang pamumuhay sa harap ng panganib: nagpapakasaya habang nasa pintuan na ang paghatol. Ang ikalawa ay ang pagbabalewala sa mga banal na bagay. Ang pangalan ng Diyos, ang Kanyang Salita, ang Kanyang iglesia, at ang Kanyang bayan ay hindi mga bagay na dapat gawing biro o abusuhin.

Pinagtawanan ni Belshazzar ang Diyos hanggang sa sandaling sumulat ang Diyos sa kanyang pader. Mas mabuting seryosohin ang Diyos ngayon, habang may panahon pa.$q$, $q$Itinuturo sa akin ng talatang ito na hindi hahayaan ng Diyos na kutyain Siya magpakailanman. Ginamit ni Belshazzar ang mga banal na bagay para sa sarili niyang kasiyahan at pinuri ang mga walang-buhay na diyos-diyosan, at pinatigil ng Diyos ang kanyang handaan sa pamamagitan ng mensaheng hindi niya maaaring balewalain. Inaamin ko na minsan ay masyadong magaan ang pagturing ko sa mga banal na bagay. Ginagawa kong biro ang kasalanan, minamadali ko ang pagsamba, o ginagamit ko nang pabaya ang pangalan ng Diyos.

Dapat kong hilingin sa Panginoon na bigyan ako ng banal na pagkatakot sa Kanya. Hindi takot na naglalayo sa akin, kundi paggalang na nagseseryoso sa Kanya.

Binabalaan din ako ng kapabayaan ng hari. Nasa pintuan na ang kaaway, at nagdaraos pa siya ng handaan. Dahil alam kong maikli ang buhay at totoo ang mga babala ng Diyos, sisikapin kong hindi mamuhay na para bang walang bukas at walang paghatol. Titigil na ako sa pagbabalewala sa mga babalang ipinapadala ng Diyos sa pamamagitan ng Kanyang Salita, ng aking konsensya, at ng mga taong nagmamahal sa akin.

Pinalalakas din ni Daniel ang loob ko. Nakalimutan siya ng bagong hari, pero hindi ng Diyos. Kapag pakiramdam ko'y hindi ako napapansin, mapagkakatiwalaan ko na alam ng Diyos ang kung nasaan ako.

Ngayong linggo, ituturing ko nang may paggalang ang oras ko kasama ang Diyos at ibibigay ko sa Kanya ang buong atensyon ko.$q$, $q$Banal na Diyos, patawarin po Ninyo ako sa mga pagkakataong binalewala ko Kayo. Bigyan po Ninyo ako ng mapitagang pusong nagseseryoso sa Inyong pangalan, Inyong Salita, at Inyong mga babala. Ilayo po Ninyo ako sa pabayang pamumuhay at sa pagbabalewala sa mga tandang ipinapadala Ninyo sa akin. Salamat po na mapagpasensya Kayo at nagpapadala Kayo ng mga taong nagbababala at nagliligtas sa mga nasa panganib. Kapag pakiramdam ko na nakalimutan na ako, ipaalala po Ninyo na lagi Ninyong alam kung nasaan ako. Tulungan po Ninyo akong mamuhay araw-araw nang bukas ang mga mata sa tunay na mahalaga. Sa pangalan ni Jesus, amen.$q$, NULL),
  (DATE '2026-12-18', $q$Alam Mo na ang Lahat ng Ito$q$, $q$Lumaki si Marvin na pinapanood ang sugal na dahan-dahang sumisira sa kanyang tatay. Naaalala niya ang mga gabing umiiyak ang kanyang nanay dahil sa mga hindi nababayarang bayarin. Naaalala niya ang pagbebenta ng kanilang maliit na TV para makabayad ng utang. Naaalala niya ang mga huwad na pangako ng kanyang tatay: "Last na 'to, promise."

Noong binatilyo pa siya, isinumpa ni Marvin na hindi siya kailanman magiging katulad nito. Ibinigay niya ang kanyang buhay sa Panginoon sa isang youth camp, at sa loob ng maraming taon ay tinupad niya ang pangakong iyon.

Ngayon, tatlumpu't dalawang taong gulang na siya, isang forklift operator sa isang bodega, may asawa at isang anak na babae. Nagsimula ito nang may kawalang-malay: ilang online games sa kanyang cellphone tuwing break. Pagkatapos ay maliliit na pustahan kasama ang mga kaibigan. Pagkatapos ay mas malalaki. Sinasabi niya sa sarili na libangan lang ito. Hindi nagtagal, itinatago na niya ang cellphone niya sa asawa niyang si Joanna, at lumiliban na sa simbahan para raw "makabawi ng tulog."

Isang araw ng sahod, malaki ang napanalunan niya. Sa sobrang tuwa, dumiretso siya sa bahay ng ate niyang si Cecilia na may dalang regalo: isang bagong-bagong rice cooker at isang sobre ng pera para sa tuition ng mga anak nito.

Tiningnan ni Cecilia ang sobre. Pagkatapos ay tiningnan niya si Marvin.

"Saan galing 'to, Marvin?"

Sinubukan niyang tawanan na lang. Hindi tumawa si Cecilia.

"Sa 'yo na lang," mahina niyang sabi, at itinulak pabalik ang sobre. "Ayoko nito." Napuno ng luha ang kanyang mga mata. "Marvin, nakita mo ang ginawa nito kay Papa. Nakita mo ang ginawa nito kay Mama. Alam mo na ang lahat ng ito. Paano mo nagagawa ang parehong bagay?"

Gusto sanang magalit ni Marvin. Sa halip, umupo siya sa plastik nitong upuan at tinakpan ng mga kamay ang kanyang mukha.

Nang gabing iyon, ipinagtapat niya ang lahat kay Joanna. Nang sumunod na Linggo, nasa simbahan na ulit siya. Binura niya ang mga app, ibinigay ang password ng kanyang cellphone sa asawa, at sumali sa isang accountability group ng mga kalalakihan.

Pagkalipas ng isang taon, si Cecilia ang unang tinawagan niya para sa isang magandang balita.$q$, $q$Inalok ni Belshazzar si Daniel ng kulay-ubeng balabal, gintong kuwintas, at ikatlong pinakamataas na posisyon sa kaharian. Diretsahan ang sagot ni Daniel: "Inyo na lang ang inyong mga regalo at ibigay na lamang ang inyong mga gantimpala sa iba" (t. 17). Matanda na ngayon si Daniel, malamang ay lampas walumpung taong gulang. Wala siyang mapapala sa pagsang-ayon ng hari, at hindi niya hahayaang maimpluwensyahan ng mga gantimpala ang kanyang mensahe.

Pagkatapos ay binigyan ni Daniel ang hari ng aral sa kasaysayan. Binigyan ng Diyos si Nebuchadnezzar ng dakilang kapangyarihan, pero nang magmataas ang puso nito, pinakumbaba siya ng Diyos hanggang sa "kilalanin niya na ang Kataas-taasang Diyos ang naghahari" (t. 21).

Pagkatapos ay dumating ang pinakamatatalim na salita sa kabanata: "Ngunit ikaw na kanyang anak, O Belshazzar, ay hindi nagpakumbaba ng iyong puso, kahit alam mo na ang lahat ng ito" (t. 22).

Iyan ang tunay na kasalanan ni Belshazzar. Hindi siya mangmang. Alam niya ang kuwento ng pagbagsak at pagpapanumbalik ng kanyang lolo. Mayroon siyang bawat dahilan para matakot sa Diyos. Sa halip, siya ay "nagmataas laban sa Panginoon ng langit," uminom mula sa mga sisidlan ng templo, at pumuri sa mga diyos-diyosang "hindi nakakakita, hindi nakaririnig, at hindi nakauunawa."

Ang huling pahayag ni Daniel ay tumatagos direkta sa puso: "Hindi mo niluwalhati ang Diyos na may hawak sa Kanyang kamay ng iyong mismong hininga at ng lahat ng iyong mga daan" (t. 23).

Isa itong babala para sa ating lumaking alam ang katotohanan. Hindi tayo maililigtas ng kaalaman lang. Maaari nating alam ang mga tamang sagot pero ayaw pa rin nating magpakumbaba. Ang bawat paghinga natin ay regalo ng Diyos. Ang tanong ay hindi kung gaano karami ang alam natin, kundi kung pinararangalan ba natin Siya sa mga alam natin.$q$, $q$Itinuturo sa akin ng talatang ito na ang pagkaalam ng katotohanan ay hindi katulad ng pagsunod dito. Alam ni Belshazzar ang nangyari kay Nebuchadnezzar, pero dumiretso pa rin siya sa parehong kayabangan. Inaamin ko na may mga aral na natutunan ko na, minsan sa masakit na paraan, na hindi ko pa rin isinasabuhay. Nakita ko na kung saan humahantong ang ilang kasalanan, pero patuloy ko pa rin silang pinaglalaruan.

Dapat kong hilingin sa Panginoon na siyasatin ang puso ko para sa anumang bahagi kung saan maaari Niyang sabihin sa akin, "Alam mo na ang lahat ng ito." Ayokong maging isang tao na nakarinig na ng maraming sermon pero hindi pa rin nagbabago.

Hinahamon din ako ng integridad ni Daniel. Tinanggihan niya ang mga regalo ng hari para maging malinaw ang kanyang mensahe. Dahil alam kong kayang patahimikin nang palihim ng pera at mga pabor ang katotohanan, sisikapin kong maging isang taong hindi nabibili ang mga salita.

Pinapakumbaba ako ng talata 23. Hawak ng Diyos ang mismong hininga ko. Dahil regalo Niya ang bawat paghinga, gagawin kong layunin na luwalhatiin Siya sa lahat ng aking mga daan.

Ngayong linggo, papangalanan ko ang isang aral na alam ko na pero hindi ko pa sinusunod, at gagawa ako ng isang tiyak na hakbang para magbago, kasama na ang paghiling sa isang tao na tulungan akong manatiling tapat sa hakbang na iyon.$q$, $q$Diyos na may hawak ng mismong hininga ko, patawarin po Ninyo ako sa mga pagkakataong alam ko ang katotohanan pero ayaw kong magpakumbaba. Siyasatin po Ninyo ako at ipakita kung saan ko inulit ang mga pagkakamaling alam na alam ko. Bigyan po Ninyo ako ng tapang na tuluyang talikuran ang mga ito. Salamat po sa mga taong nagmamahal sa akin nang sapat para sabihin sa akin ang totoo. Panatilihin po Ninyong tapat ang aking mga salita at malaya ang puso ko sa impluwensya ng mga regalo at pabor. Sa bawat hiningang ibinibigay N'yo sa akin, nawa'y luwalhatiin ko Kayo. Sa pangalan ni Jesus, amen.$q$, NULL),
  (DATE '2026-12-19', $q$Tinimbang at Natagpuang Kulang$q$, $q$Nasa dulo ng isang maalikabok na daan malapit sa ilog ang junk shop ni Bernardo. Tuwing umaga, itinutulak ng mga nangangalakal ng basura ang kanilang mga kariton papunta sa kanyang timbangan, dala ang mga sako ng plastik na bote, karton, scrap na bakal, at lumang kawad na tanso. Para sa marami sa kanila, ang ibinabayad ni Bernardo ang tanging makakain nila sa araw na iyon.

Ipinagmamalaki ni Bernardo ang pagiging patas niya. "Honest timbang," sabi niya. "Kaya bumabalik ang mga tao."

Nang magsimulang tumulong sa shop ang pamangkin niyang si Rex, natuwa si Bernardo. Mabilis si Rex sa numero at magaling makitungo sa mga customer. Lumakas ang negosyo. Nagsimulang mamalagi si Bernardo sa bahay at ipinaubaya na kay Rex ang pagtitimbang.

Ngunit isang hapon, dumating sa bahay ni Bernardo ang isang matandang nangangalakal na nagngangalang Ignacio. Hinubad niya ang kanyang sombrero at kinakabahang hinawakan ito.

"Sir, pasensya na po sa abala. Ilang buwan na po akong nagdadala ng parehong punong sako ng bote linggo-linggo. Dati, walong kilo ang timbang nito. Ngayon, laging anim na lang." Nag-atubili siya. "Baka po tumatanda lang ako."

Pumunta si Bernardo sa shop nang gabing iyon. Kinuha niya ang isang limang-kilong sako ng bigas na kabibili lang niya at inilagay sa timbangan. Apat na kilo ang lumabas. Natagpuan niya ang maliit na piraso ng bakal na itinago ni Rex sa ilalim.

Matagal na nakaupo si Bernardo sa madilim na shop.

Kinaumagahan, ipinatawag niya si Rex. Walang sigawan, isang tahimik at seryosong usapan lang na nagtapos sa pag-iyak ni Rex. Pagkatapos ay inilabas ni Bernardo ang isang lumang kuwaderno at isa-isang inalala ang bawat pangalang kaya niyang maalala.

Sa sumunod na buwan, hinanap niya ang pinakamaraming nangangalakal na kaya niyang hanapin at ibinalik ang halagang nadaya sa kanila. Naubos dito ang malaking bahagi ng kanyang ipon.

Nang matanggap ni Ignacio ang kanyang sobre, napaiyak siya. "Sir, hindi n'yo naman po kailangang gawin 'to."

"Kailangan," sabi ni Bernardo. "Dapat nagsasabi ng totoo ang timbangan."$q$, $q$Sa wakas, binasa ni Daniel ang nakasulat: "MENE, MENE, TEKEL, PARSIN." Mga salitang Aramaiko ito para sa mga timbang at sukat, parang pagsasabing "binilang, binilang, tinimbang, hinati." Kung sila lang, walang saysay ang mga ito. Pero ibinigay ng Diyos kay Daniel ang kahulugan.

MENE: "Binilang ng Diyos ang mga araw ng iyong paghahari at winakasan na ito" (t. 26). Akala ni Belshazzar, tuloy-tuloy lang ang kanyang paghahari. Pero nabilang na ng Diyos ang bawat araw, at dumating na ang huli.

TEKEL: "Tinimbang ka sa timbangan at natagpuang kulang" (t. 27). Isa ito sa pinakamabigat na linya sa Bibliya. Inilagay ng Diyos ang buhay ng hari sa Kanyang perpektong timbangan. Ang lahat ng kanyang yaman, kapangyarihan, handaan, at kayabangan ay walang timbang.

PERES: "Hinati ang iyong kaharian at ibinigay sa mga Medo at Persiano" (t. 28).

Nakapagtataka, pinarangalan pa rin ni Belshazzar si Daniel gaya ng ipinangako niya. Pero huli na ang lahat. "Nang gabi ring iyon, pinatay si Belshazzar na hari ng mga Caldeo" (t. 30). Bumagsak ang dakilang lungsod ng Babilonia sa loob ng isang gabi, gaya ng sinabi ng Diyos.

Bawat isa sa atin ay titimbangin balang araw sa timbangan ng Diyos. At ang tapat na katotohanan ay lahat tayo, kung sa sarili lang natin, ay "matatagpuang kulang." Wala ni isa sa atin ang umaabot sa kabanalan ng Diyos.

Kaya napakagandang balita ng ebanghelyo. Tumapak si Jesus sa timbangan para sa atin. Ipinamuhay Niya ang perpektong buhay na hindi natin kayang ipamuhay at tinanggap Niya ang hatol na nararapat sa atin. Kapag nagtiwala tayo sa Kanya, nakikita tayo ng Diyos na nadaramitan ng Kanyang katuwiran. Kay Cristo, hindi na tayo natatagpuang kulang.$q$, $q$Itinuturo sa akin ng talatang ito na sinusukat ng Diyos ang buhay ko nang may perpektong katumpakan. Akala ni Belshazzar, marami pa siyang panahon, pero bilang na pala ang kanyang mga araw. Inaamin ko na madalas akong namumuhay na para bang lagi akong may bukas para ayusin ang kaugnayan ko sa Diyos, para patawarin ang isang tao, o para baguhin ang alam kong mali. Dahil alam kong binibilang ng Diyos ang mga araw ko, dapat ko nang itigil ang pagpapaliban sa pinakamahahalagang bagay.

Pinapakumbaba ako ng salitang TEKEL. Kung ilalagay ang buhay ko sa timbangan ng Diyos ngayon, nang hiwalay kay Cristo, matatagpuan itong kulang. Hindi kailanman mapapantayan ng aking mabubuting gawa, ng aking pagsisimba, at ng aking reputasyon ang timbang na iyon.

Pero dahil kay Jesus, hindi ko kailangang matakot sa timbangan. Ibinigay Niya sa akin ang Kanyang katuwiran. Dahil sa biyayang ito, sisikapin kong mamuhay nang may pasasalamat, hindi nang may takot.

Pinaaalala rin sa akin na maging tapat sa sarili kong "pagtitimbang." Patas ba ang pagsukat ko sa iba? Tapat ba ako sa aking trabaho, negosyo, at mga salita?

Ngayong linggo, aayusin ko ang isang bagay na matagal ko nang ipinagpapaliban, paghingi man ng tawad, pagbabayad ng utang, o isang hakbang ng pagsunod, dahil hindi ko alam kung ilang araw na ang binilang ng Diyos para sa akin.$q$, $q$Matuwid na Diyos, binibilang po Ninyo ang mga araw ko at tinitimbang N'yo ang bawat puso. Inaamin ko po na sa sarili ko ay kulang ako sa Inyong kaluwalhatian. Salamat po sa pagpapadala Ninyo kay Jesus para tumayo sa aking lugar at damitan ako ng Kanyang katuwiran. Dahil sa Kanya, hindi ako natatagpuang kulang. Tulungan po Ninyo akong mamuhay nang may pasasalamat at pagmamadali, hindi sinasayang ang mga araw na ibinigay N'yo sa akin. Gawin po Ninyo akong tapat sa lahat ng aking pakikitungo, at tulungan po Ninyo akong gawin ngayon ang hindi ko dapat ipagpaliban hanggang bukas. Sa pangalan ni Jesus, amen.$q$, $q$Ngayong linggo, pinanood natin kung paano hinarap ng Diyos ang dalawang mapagmataas na hari. Noong Lunes, nanaginip si Nebuchadnezzar ng isang malaking punong pinutol, at ang tuod lang ang naiwan sa lupa. Noong Martes, buong pagmamahal pero buong tapang na sinabi ni Daniel sa hari ang katotohanan at hinikayat itong magsisi. Noong Miyerkoles, nagyabang ang hari, "Ako ang gumawa nito," at pinakumbaba siya ng Diyos hanggang tumingala siya sa langit at pinuri ang Kataas-taasan. Noong Huwebes, kinutya ng kahalili niyang si Belshazzar ang Diyos sa handaang may lasingan, at may kamay na sumulat sa pader. Noong Biyernes, sinabi sa kanya ni Daniel, "Alam mo na ang lahat ng ito," pero hindi mo pinakumbaba ang iyong puso. At ngayong araw, binasa natin ang hatol: tinimbang sa timbangan at natagpuang kulang. Bumagsak ang Babilonia nang gabi ring iyon.

Dadalhin tayo ng susunod na linggo sa Pasko. Makikita natin si Daniel, matanda na ngayon, na patuloy na nananalangin gaya ng dati, kahit nangangahulugan ito ng yungib ng mga leon. Pagkatapos, sa mismong araw ng Pasko, babasahin natin ang pangitain ni Daniel tungkol sa "Isang tulad ng Anak ng Tao" na dumarating sa mga ulap para tanggapin ang walang-hanggang kaharian. 🏁$q$),
  (DATE '2026-12-21', $q$Walang Matagpuan$q$, $q$Anim na taon nang ingat-yaman ng kooperatiba ng mga magsasaka si Rosalie. Asawa siya ng isang magsasaka ng palay na nakatapos lang ng dalawang taon sa kolehiyo, pero inaalagaan niya ang mga libro na parang bangko. Nakasulat ang bawat pisong pumapasok. May resibo ang bawat pisong lumalabas. Tuwing ikatlong buwan, nagpapaskil siya ng isang simpleng ulat sa bulletin board ng opisina ng kooperatiba para makita ng lahat ng miyembro.

Nang magsimulang pag-usapan ng board ng kooperatiba na gawin siyang general manager, hindi natuwa ang ilan. May sarili nang kandidato ang dalawang board member na sina Celso at Ramir, isang kamag-anak ni Celso. Nagsimula silang magbulungan.

"Bakit ang tahimik ng treasurer?" tanong nila sa mga pulong. "Baka may itinatago siya. Dapat magpa-audit tayo sa labas."

Hindi nakipagtalo si Rosalie. "Sige po," sabi niya. "Ituloy n'yo po."

Kumuha ang kooperatiba ng isang auditor mula sa lungsod. Sa loob ng dalawang linggo, sinuri niya ang anim na taon ng mga rekord: mga ledger, bank statement, resibo, at mga papeles ng pautang. Sa bawat ilang araw, kinukumusta siya nina Celso at Ramir. "May nakita na ba?"

Sa general assembly, tumayo ang auditor para iulat ang kanyang natuklasan. Punô ang bulwagan. Nakaupo sina Celso at Ramir sa unang hanay.

"Marami na akong na-audit na kooperatiba," sabi ng auditor. "Kadalasan, may nakikita ako: nawawalang resibo, hindi maipaliwanag na pag-withdraw, pabayang pagkukuwenta. Dito, wala akong nakita." Itinaas niya ang isang makapal na folder. "Naitala ang bawat sentimo. Sa totoo lang, hindi pa ako nakakakita ng ganito kalinis na libro."

Nagpalakpakan ang bulwagan. Napayuko si Rosalie sa kanyang mga kamay na nahihiya.

Maagang umalis sina Celso at Ramir.

Nang gabing iyon, dumaan sa bahay niya ang isang matandang magsasakang nagngangalang Mauricio, may dalang isang supot ng sariwang itlog. "Ma'am Rosalie," sabi niya, "naghanap sila ng dumi. Ang tanging nakita nila ay ang katotohanan."$q$, $q$Bumagsak na ang Babilonia, at isang bagong imperyo na ang namamahala. Inorganisa ni Haring Dario ang kanyang kaharian sa ilalim ng 120 opisyal at tatlong punong tagapamahala. Isa sa kanila si Daniel, na nasa walamupu’t mahigit na ang edad. Kahit sa ganitong edad, lubos na namukod-tangi si Daniel kaya plano ng hari na ilagay siya sa ibabaw ng buong kaharian.

Dahil dito, nainggit ang ibang mga opisyal. Kaya naghanap sila ng kahit anumang maipaparatang o magagamit laban sa kanya. Sinuri nila ang kanyang trabaho, pananalapi, at mga desisyon. Ibinibigay ng talata 4 ang resulta: "wala silang natagpuang paratang o katiwalian, dahil siya'y mapagkakatiwalaan, at walang kapabayaan o katiwaliang natagpuan sa kanya."

Napakagandang patotoo! Walang suhol. Walang shortcut. Walang katamaran. Naglingkod si Daniel sa ilalim ng maraming hari at imperyo, at malinis ang kanyang rekord.

Kaya binago ng kanyang mga kaaway ang kanilang taktika. "Hindi tayo kailanman makatatagpo ng paratang laban kay Daniel, maliban kung may matagpuan tayo laban sa kanya tungkol sa kautusan ng kanyang Diyos" (t. 5). Alam nila na ang tanging paraan para mabitag si Daniel ay sa pamamagitan ng kanyang katapatan sa Diyos.

Nilinlang nila ng matatamis na salita ang hari para pumirma sa isang batas: sa loob ng tatlumpung araw, walang sinumang maaaring manalangin kaninuman maliban sa hari. Ihahagis sa mga leon ang sinumang sumuway. At sapagkat ito ay batas ng mga Medo at Persiano, hindi na ito maaring ipawalang-bisa.

Ito ang layunin para sa bawat mananampalataya: mamuhay sa paraang ang tanging "paratang" na maibibintang sa atin ay ang ating debosyon sa Diyos. Ang integridad sa ating trabaho at pananalapi ay hindi lang nagpoprotekta sa atin. Itinuturo nito ang mga tao sa Diyos na ating pinaglilingkuran.

Kung may susuri sa buhay mo ngayon, ano ang matatagpuan nila?$q$, $q$Itinuturo sa akin ng talatang ito na ang integridad ay isa sa pinakamatibay na patotoong maibibigay ko. Sinuri ng mga kaaway ni Daniel ang kanyang trabaho, pera, at mga gawi at wala silang natagpuan. Ang tanging magagamit nila laban sa kanya ay ang kanyang katapatan sa Diyos. Inaamin ko na hindi laging makalulusot ang buhay ko sa ganoong uri ng pagsusuri. May maliliit na shortcut akong ginagawa, maliliit na pagmamalabis na sinasabi ko, at maliliit na bahagi ng katamaran na pinalulusot ko.

Dapat kong hilingin sa Panginoon na siyasatin ako at ipakita ang anumang bagay sa aking trabaho, pananalapi, o mga salita na magdadala ng kahihiyan sa Kanyang pangalan. Dahil alam kong pinapanood ng mga tao kung paano namumuhay ang mga Kristiyano, sisikapin kong maging mapagkakatiwalaan sa maliliit at malalaking bagay.

Pinaaalala rin sa akin na ang katapatan ay maaaring magdulot ng inggit sa iba. Walang ginawang masama si Daniel, pero may mga nagbalak laban sa kanya. Dahil dito, hindi ako magugulat kung may magalit sa aking integridad, at hindi ako tutugon nang may kapaitan.

Ngayong linggo, pipili ako ng isang bahagi kung saan ako naging pabaya, pagtupad man sa aking salita, paghawak ng pera, o mahusay na paggawa ng aking trabaho, at aayusin ko ito. Gusto kong ang buhay ko ay maging bukas na aklat na tumuturo sa Diyos.$q$, $q$Tapat na Diyos, nais ko pong mamuhay nang may integridad sa harap Ninyo at sa harap ng mga tao. Siyasatin po Ninyo ang puso ko at ipakita ang anumang bahagi ng kawalang-katapatan, kapabayaan, o pakikipagkompromiso. Tulungan po Ninyo akong maging mapagkakatiwalaan sa pinakamaliliit na bagay. Kapag naghahanap ang iba ng mali sa akin, nawa'y pusong nakatalaga sa Inyo lamang ang kanilang matagpuan. Ingatan po Ninyo ako mula sa kapaitan kapag hindi ako nauunawaan o kinakalaban. Nawa'y maging malinaw at tapat na saksi ang buhay ko sa Diyos na aking pinaglilingkuran. Sa pangalan ni Jesus, amen.$q$, NULL),
  (DATE '2026-12-22', $q$Gaya ng Dati$q$, $q$Gabi-gabi sa eksaktong alas-otso, binabasahan ng kwento ni Lolo Simeon ang apo niyang si Ethan. Umuupo siya sa lumang upuang yantok sa tabi ng bintana, isinusuot ang makapal niyang salamin, at binubuksan ang anumang librong pinili ni Ethan. Pagkatapos, bago matulog si Ethan, lagi niyang itinatanong ang parehong tanong: "Ano ang pinakamagandang bahagi ng araw mo?"

Ganoon na ito mula noong apat na taong gulang si Ethan.

Nang siyam na taong gulang na si Ethan, nagkagulo ang lahat sa bahay. Gabi-gabing nag-aaway ang kanyang mga magulang, at pagkatapos ay umalis ang kanyang tatay. Nagsimulang mag-double shift sa pabrika ang kanyang nanay. Tensyonado at tahimik ang bahay. Tumigil na sa pagsasalita si Ethan sa paaralan. May mga gabing hindi siya kumakain.

Sinabi ng mga kamag-anak kay Lolo Simeon, "Hayaan mo na muna ang bata. Masyado siyang nalulungkot para sa mga kuwento ngayon."

Pero pagsapit ng alas-otso noong unang kakila-kilabot na gabing iyon, umupo si Lolo Simeon sa upuang yantok, isinuot ang kanyang salamin, at binuksan ang isang libro. Nanatili si Ethan sa kanyang kuwarto. Nagbasa pa rin nang malakas si Lolo Simeon, sapat ang lakas para marinig ni Ethan sa likod ng pinto.

Kinabukasan ng gabi, ginawa niya ulit ito. At sa sumunod pa.

Sa ikalimang gabi, lumangitngit ang pinto. Lumabas si Ethan, umupo sa sahig sa tabi ng upuan, at isinandal ang ulo sa tuhod ng kanyang lolo. Nagpatuloy sa pagbabasa si Lolo Simeon na para bang walang nangyari.

Sa pagtatapos ng kabanata, mahina niyang itinanong, "Ano ang pinakamagandang bahagi ng araw mo?"

Matagal na natahimik si Ethan. Pagkatapos ay sinabi niya, "Ito po."

Makalipas ang maraming taon, sa kanyang pagtatapos sa kolehiyo, ikinuwento ito ni Ethan sa harap ng kanyang mga kaklase at guro. "Nang magbago ang lahat," sabi niya, "hindi nagbago ang lolo ko. Patuloy lang niyang ginawa ang lagi niyang ginagawa. Iyon ang nagligtas sa akin."$q$, $q$"Nang malaman ni Daniel na napirmahan na ang kasulatan..." (t. 10). Alam ni Daniel ang batas. Alam niya ang parusa. At ano ang ginawa niya? Umuwi siya, binuksan ang kanyang mga bintana na nakaharap sa Jerusalem, lumuhod, "nanalangin, at nagpasalamat sa kanyang Diyos, gaya ng ginagawa niya noon."

Pansinin ang tatlong bagay tungkol sa buhay-panalangin ni Daniel. Una, regular ito: tatlong beses sa isang araw. Hindi pang-emergency na button ang panalangin para kay Daniel. Ito ang ritmo ng kanyang buhay. Ikalawa, kasama rito ang pasasalamat, kahit sa araw na nalaman niyang maaari siyang mamatay. Ikatlo, ginawa niya ito "gaya ng ginagawa niya noon." Hindi siya nagtago, at hindi rin siya nagpakitang-gilas ng paglaban. Tumanggi lang siyang baguhin ang kanyang tapat na gawi.

Kaya hindi siya natinag ng krisis. Ang lakas na kailangan niya sa yungib ng mga leon ay nabuo sa libu-libong karaniwang araw ng panalangin.

Naghihintay ang kanyang mga kaaway. Nahuli nila siyang nananalangin at nagmadaling pumunta sa hari. Si Dario ay "labis na nabagabag" (t. 14) at buong araw na naghanap ng paraan para makalusot, pero nakulong siya sa sarili niyang batas. Sa wakas, ibinigay niya ang utos. Inihagis si Daniel sa yungib, at tinakpan ng bato at tinatakan ang pasukan.

Pero pakinggan ang sinabi ng hari: "Iligtas ka nawa ng iyong Diyos, na patuloy mong pinaglilingkuran!" (t. 16). Kahit ang paganong haring ito ay napansin na hindi nagbabago ang pananampalataya ni Daniel.

Ang mga gawing binubuo mo ngayon ang magtatawid sa iyo sa krisis ng bukas. Huwag nang hintaying mapunta ka pa sa yungib ng mga leon bago matutong manalangin.$q$, $q$Itinuturo sa akin ng talatang ito na ang lakas na kailangan ko para sa krisis ng bukas ay nabubuo sa karaniwang katapatan ngayon. Hindi biglang naging taong mapanalanginin si Daniel nang mapirmahan ang batas. Ilang taon na siyang nananalangin nang tatlong beses sa isang araw. Inaamin ko na madalas ay pabago-bago ang buhay-panalangin ko. Mas nananalangin ako kapag may problema at mas kaunti kapag maayos ang lahat.

Dapat kong hilingin sa Panginoon na tulungan akong bumuo ng matatag na gawi ng panalangin, pagbabasa ng Bibliya, at pasasalamat, hindi bilang relihiyosong tungkulin, kundi bilang regular na ritmo ng aking kaugnayan sa Kanya.

Lubos akong naantig na nagpasalamat si Daniel sa mismong araw na nalaman niyang maaari siyang mamatay. Dahil alam kong ang pasasalamat ay makapangyarihang sandata laban sa takot, sisikapin kong magpasalamat sa Diyos kahit madilim ang mga kalagayan.

Hinahamon din ako ng mga salitang "gaya ng ginagawa niya noon." Kapag dumarating ang panggigipit, natutukso akong itago ang aking pananampalataya o kaya'y ipagmalaki ito. Wala sa dalawa ang ginawa ni Daniel. Nanatili lang siyang tapat.

Ngayong linggo, magtatakda ako ng regular na oras at lugar para makipagkita sa Diyos araw-araw, at iingatan ko ito. Gusto kong maging ganoon katatag ang aking pananampalataya na kahit ang mga tao sa paligid ko ay makapagsasabing patuloy kong pinaglilingkuran ang Diyos.$q$, $q$Panginoon, turuan po Ninyo akong manalangin tulad ni Daniel, nang tapat, regular, at may pusong mapagpasalamat. Patawarin po Ninyo ako sa pagturing ko sa panalangin na parang pang-emergency na button sa halip na araw-araw na pakikipag-usap sa Inyo. Tulungan po Ninyo akong bumuo ng mga gawi ng debosyon na magpapanatili sa akin na maging matatag kapag dumarating ang mga pagsubok. Kapag tumitindi ang panggigipit, bigyan po Ninyo ako ng tapang na huwag itago ang aking pananampalataya at ng kababaang-loob na huwag itong ipagmalaki. Nawa'y makita ng mga tao na patuloy ko Kayong pinaglilingkuran, sa mabubuti at mahihirap na panahon. Sa pangalan ni Jesus, amen.$q$, NULL)
  ) AS v(entry_date, title_tl, story_tl, explanation_tl, response_tl, prayer_tl, weekly_summary_tl)
 WHERE d.entry_date = v.entry_date
   AND d.church_id = (SELECT id FROM public.churches WHERE slug = 'rosehill')
   AND (d.tl_status IS NULL OR d.tl_status = 'draft');

INSERT INTO public.schema_migrations (version, filename, note)
VALUES ('131', '131_devo_2026_12_tl_final_batch1.sql',
        'S116 Dec 2026 Tagalog final text (editors) for Dec 1-5,7,16-19,21-22; marked reviewed')
ON CONFLICT (version) DO UPDATE
  SET filename = EXCLUDED.filename, note = EXCLUDED.note, applied_at = now();

-- Self-verify (every row should read PASS)
SELECT 'the 12 days are reviewed (expect 12)' AS checkpoint,
       CASE WHEN (SELECT count(*) FROM public.devotionals
                   WHERE church_id = (SELECT id FROM public.churches WHERE slug='rosehill')
                     AND entry_date IN (DATE '2026-12-01', DATE '2026-12-02', DATE '2026-12-03', DATE '2026-12-04', DATE '2026-12-05', DATE '2026-12-07', DATE '2026-12-16', DATE '2026-12-17', DATE '2026-12-18', DATE '2026-12-19', DATE '2026-12-21', DATE '2026-12-22')
                     AND tl_status = 'reviewed') = 12
            THEN 'PASS' ELSE 'FAIL' END AS status
UNION ALL
SELECT 'other December days still draft or reviewed (none lost)',
       CASE WHEN NOT EXISTS (SELECT 1 FROM public.devotionals
                   WHERE church_id = (SELECT id FROM public.churches WHERE slug='rosehill')
                     AND entry_date BETWEEN DATE '2026-12-01' AND DATE '2026-12-31'
                     AND (tl_status IS NULL OR title_tl IS NULL))
            THEN 'PASS' ELSE 'FAIL' END
UNION ALL
SELECT 'ledger 131',
       CASE WHEN EXISTS (SELECT 1 FROM public.schema_migrations WHERE version = '131') THEN 'PASS' ELSE 'FAIL' END;
