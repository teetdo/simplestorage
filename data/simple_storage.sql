-- MySQL dump 10.13  Distrib 8.0.45, for Win64 (x86_64)
--
-- Host: localhost    Database: simple_storage
-- ------------------------------------------------------
-- Server version	8.0.45

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `files`
--

DROP TABLE IF EXISTS `files`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `files` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) DEFAULT NULL,
  `file_path` varchar(255) DEFAULT NULL,
  `file_size` bigint DEFAULT NULL,
  `is_public` bit(1) NOT NULL,
  `malware_status` varchar(255) DEFAULT NULL,
  `mime_type` varchar(255) DEFAULT NULL,
  `original_name` varchar(255) DEFAULT NULL,
  `system_name` varchar(255) DEFAULT NULL,
  `folder_id` bigint DEFAULT NULL,
  `user_id` bigint DEFAULT NULL,
  `visibility` varchar(255) DEFAULT NULL,
  `data` longblob,
  PRIMARY KEY (`id`),
  KEY `FKe9awb46i258gxwjtbjprmtpmi` (`folder_id`),
  KEY `FKdgr5hx49828s5vhjo1s8q3wdp` (`user_id`),
  CONSTRAINT `FKdgr5hx49828s5vhjo1s8q3wdp` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `FKe9awb46i258gxwjtbjprmtpmi` FOREIGN KEY (`folder_id`) REFERENCES `folders` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `files`
--

LOCK TABLES `files` WRITE;
/*!40000 ALTER TABLE `files` DISABLE KEYS */;
INSERT INTO `files` VALUES (14,'2026-04-12 07:19:30.147805',NULL,12207,_binary '\0','safe','image/jpeg','tsumiki.jpg',NULL,NULL,1,'public',_binary ' \╪ \α\0JFIF\0\0\0\0\0\0 \█\0ä\0\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\r\r\r\n\r\n\n\n └\0\0á\0á\0 \─\0\0\0\0\0\0\0\0\0\0\0\0\0	\0 \─\0F\0\0\0\0\0!1AQ\"aqü\≡2æí▒#BRr┴\╤b\ß\±$3CcéÆ	Sâó▓\┬\╥ \─\0\0\0\0\0\0\0\0\0\0\0\0\0\0 \─\0A\0\0\0\0\0!1AQaqüæí▒┴\≡\"2\╤\ß#B\±br3R$SÆó\╥4C\┬ \┌\0\0\0?\0\ΘφÉûÆ}K9┤Ä│U\µ▄çk%vÄ¼¡ï¡ï╗\╚\∞ƒ-ƒPL\╓·\╔E«{;\φT\≈ƒæ\╧\╠■╢╢⌐S\⌠\╚BV┤\"\σ«╩ö⌐E\πÜ∙x+)í%\┼7TQ\▌gS\\öox\∩=_hk/\ß\≥■VùA¥aà\÷ \0\ß(ç&c┐;Æ=╨╜3╗b3\┘\╩xf4\≥│\≈4\┌╞Ç╨⌐\⌠m\⌡kÜÄ5]äe░c│bÿ╡j┐Æ╡√╜z\⌡\├ûÜ\╫0xA\εë■~╣[`\┬u╡┌ÜoG\'\\\╞Q0~ó\╥\0æ¼₧ÜHº0\πÉ\┌rxªk\σ\▀\φq\0╗31ε│ì1-K║¬~¼£\╔=\▄}┴gURkà8Qä\≤%Mª>U\▐d√f\±!k½cé╥¡ï╖v#EàùI^╢╓ù¡Ñ╡é\╓Yë\╩DÅ+n-û\╥┼àM,íÜC■ÆÜ\εt{S\δ+K¿~UMl\╧\╒w\σ:ò┤IWP¢o4┐ò£6F	#»Å\≤\τeä\╓\⌡\Z\▀Q\╪]}»~^╗┐Y\÷ƒRú\╥ \0\Φë▐ÉnH\φ╖\Σ\≈\µ,²\τ\╥9¬²\rúÅ\µª\nú_C\⌠\≥╡R,\╚b╝S(²▓R╢¼»»\\m╡¡\ßD╖\╪I∙O\╧\╫?;Y\┘\Σ\Σ+ª\τZÖRkòΣ╕ôƒ	τ»«6Kÿ\π\n\Γò\σK¬M\╫î\'a8])vç_6\τOÖRZk\δ\╓väT\╪PM╣Nk£°»\╚z\╓\╫TLR¿H7Z\∞\╟\⌠ó.\╧\█\Γ\0my\≡°\±░\╙\Z\Γ1]*¡88\'z5ü-╕QÄ	½|6┐UA\▄h└╝\├6@Ä±»òñ\█R\δj╡è=\┼N¬ôƒ╕*ⁿ(\≈F]\┬f{└ê╪Ç\┼GL╔ò$\┘\╫yÑj4~\█_ \─└\┬V\╒\╒lh\╘²╜\╪+\nW\⌡┘¢╗╘┐e\⌠¿b*ºv4²PƒôTT╤ÄiÜfx+añÜ\µ\Ω╕AR▌ë┤)\╘\φ#\Ze└\≥#Q\α`┌║│KF⌐	\╦X/lφöúj\∩%\n^\▌ES\╩e┐\┌$ⁿ-ö₧ⁿ\Z%[╣\φf.*╡·n╣,üë╜\├\µO\─\▌kjz*\ß\┬HàSWJ\█0²S\╩Tj╖N\╘g*~\÷3\≡╝¡5║í²┴W¥1Cq\εZ\÷çH\"║4\Σô5ì Çt:ee2\┼\⌠\\I)ï╗å]░6₧ \0╟¬q\▄\φ╜K░▒ûI\∞¥85ó]▒┌óBsFS,{ë▄ê!┼¬J!)ïmo]*R3fus#\≤é°=╓ùJ\▌\⌡~Éÿ⌐Y┤\±qP²ú╛Wç97V8\╫═ÿO╣V<\φuKG\╙h∙\±*ó«É$\├\▀Kw+W3ü¬\╟\φGüc\≡\╥Rà	G\r»X`	H\÷2α¼ÿ@YbäüV\σ▐á\≤vM\πC⌐kr[▓s\█V\'1ùJ┘ö\≤\≥\⌡\δ\÷░\δ\╩\"h\─\φ\δ\╟\╘w■\═\'êP╜┤~┘Ä╣Å9}\÷╢ú■ÉAw \0ⁿ\├═⌐\┌\≤s¬*\╠\÷áHî\π\▀\┬╘¡{D«é\Ω\╒\▐\╙\r∙qS¡ùHäPD#\╬╠╗4╠ôë\═E║Uo▒A■`>\σ6│╤â\⌡ºüU║D\┼8ä\╤╤ì\⌡4\═)9╢8G&Öì2Å\╓f\Θ6╗>▐¬&ìpâL╖ⁿ\≈·)N\╓\▄[╜I\∞\αo─É3\∩\Z16¼Ñ{Vû\┘Ä*╞Ñ¥*â░Cì\π\▌\nöN}Ñ\α\├O8Sb+{\╞V\├#╣W▓}v&*u\╪{,\╚NR¼Tæ\╩WQ\δ+I{\Z\±Üc¥L\╦S>\▀\╪oT-ä	æ\≤1ƒ┐\╞╥¿╜┤\≡à\n\µô\δ~\ε\⌠\╩7\⌡╞â₧D∙\≡Å}ƒ5\─D\0X╛`æ\Γ£n[ÅO\∩37\┬}yY│^r	\µ╪┤b\∞|²\╓\Φè\0P\0╜|s│\┼\╞J₧\┌aé\Z!mX\╙/?\τ√Y)@ö╨╛\╘Aà*:⌐\╚9ªdº·\n√\─\┌\φi╣\┌\─)╠╗¿\╤\∩\▀4¥Gtz\╓\╥\─å\Θv$⌐Ä\µnÇ┤¿║║c\∩?\├>g\┬\╘╫╖┌ƒ#;J╡│▒\╫\Z\∩l\╘\δn│╙ñE$\╠\0eäFáqÄ¥⌐(j╛á\δ\nµ╢│Xz▒°AkÉ=u/\╬O╣*▒U\┘²\"9!½VôV}√\┼6R\σδù¼■v\Zz!f╥ù╣\⌡\ß¼Y	┴╜Awì>╒ÅxÄⁿà¡\Φ;\⌠\╨Næau\▀r&mZ9½r■╢¼\0\╒w\╤\Φ£x\'3i**åt½K\∞U╣T╔ü8╡₧ÄtVì\α¿\┬h₧\─▌╕;\╧IQian░▒ÿY\╞I\ε\╥YΘ¡Ñ\▀\█TsìI\╧%\Z\╩\ßìhº|\╤ú\╦;P½ÉÖ╢\═ΩÜú5B┌¥#∙\≡\πm\╙\╓/Ö\≡X²P\╥]ÆV*I\┬`h)\╥u\0╞╢8av¿\╓\╧\╒\╘\r:╣Nû┤h│Çñ8¡Ç∙z\╩\╪\╤+\α>╜elò£\╨\÷┼å6,]╗╜Kf+-xÅ?ì▒mk\╧\⌠■╢\╘%\╚Em\╤\▐¿╕2Ç4 |\∞{jh╝┐a█╗é\'┤╣Z┤lR-½ytª╠É╠úê\πº!f(╡«xk▓O\╒.\r%ú\╪\⌡\▐\n\⌡P19\0G\rⁿ\≤▒%\Σ1üâ\▄*+0\\\τ<■1\╟\▀\σ\÷p\∞Å\\t\⌡²(£¡\┌0C\≥\Θæ)\╘jHH└p▒\nOhG<ó><¼Kmá.kS@qc3 \0╕=\Z\╤\⌡_B\⌡\╒Qñç░ûé8\ß\'Æè \0\ε┬û$│\πÇO\╩\╙\⌠\╒\╘l \0⌐j»°½\╨ \0¿R¬N\≤O\ε}\÷+┤k9$N@\σÉ\ß\±\⌡\π`B╞╕Cé/sL┤º{ÑRUO0\rÆDYÿö╧┐ù<Wj╝\╒z\╧\÷\╟ \0m\"\┘·òZ\ε)║\╠\╫ah▄å√ç╖i╤¿q)b▌ö+	?²▓=\╓#╛ñ·¼\ZºÜ▓¿\╩N21╪ï;F·1\┬\0ô<<9₧QaV░╝\Ω┤I(ö╕0k8\αOz7⌐»9RªHUⁿN2,\┘²╙ùs~\\╩¼\φÅ╒╜\▌\▌\Zÿ╜\ΓS1»-\╞_\Γh\╚e└\rgîwïXæè¡\┬\┌╫ê*81#└ÇO\Θ\Z[IKc^<-┤â╛Ñ_F╪╖╡cR¡▒`+\τY¥│5ÿÇ╛=q\╟>┐¡│╝N!|5}s╢,+\┘\█Mæ\├.Dg⌐╧╕\τ£┘¬┤àFû╕`£ÑT\╙pssDì╗╜ñ\▌╓Ñ3╛\╔\╘\µA ╧╗ü\Σl?F\╥+\Zo\µ\σ[¡j!\∞\ΣT\'q⌐╚¿\τï\αS■Z°╛#\πiÄ⌐å─¢_û£q\≤ⁿB Ä\╩O!·O\╧\╫*╣\╟b\╞9\╨\╓\µrUÆ√╕\⌡┘¥\σ{N═úq$√à║à.É█▒ì`k░\0l╪╕ò\≡;LV¿Ω«║╖\╓qsÅ·Öô11╝\÷qR-\┼\Φ\α\⌡è\╬ò ⌐G┴ç\╟0 \0\╚e\±ü}\╥6╜àö█ÿ\╞@>N\nUù°7uaW«║»M┌ñÜnsr\αXgr│W√Æ\δÆºë╖3\╓1│åéR╒ª\0\0h4╢mZ9/Tª \µé9âæ\δi)W√\═╗\╓*DÜOt`ñ\'\≤&²,eA┬╜b\n╕gQZx\╚N\█{\Ω\▐YT2┴A√\∞@ôñ\╞f2\╚Fvb¥│-ÿ_Öî╙Å«δçål£ù\═\∞\▌n¼\┼*lUQt\Γ~9\≈ÿô\╬\┘ip\╧\╘pÖ;Ænm\▄\≥²ƒ\╤\═AD²\Σ\╔BàK$k>>\ZvÉgY½√wîq\ß┴(X8▓q¥\▄8ñw\φ─¿3=%\╫ⁿAú°\╧}ò\±═ÿ\r\'▒`▓~\±▐╖P\▌Aëö╓á0┴\÷º&£\Γ8Gö\±üƒv1\▌\╔&\╙·çzU \0$ \0¥G²\┘\▐\┌°\╙■\╟w,°?\δoz└\ε\≡zG²q\δ\╦\ßl°\µ\φk╗û■	\╟\ΘpZp½ìSe\Ω[g┤âePê├░ä╒┤7F\≥T┌ù\╦>\╚R\'/\Γe\≈╠¢:.\Θ;\≈-|%V\∞_(\∞*Ñé``\─└┼É>dF~6t\╫`n┤ª:çùD$░H:îê\ΣFá\≥│└╚ö╓¼NWmÄ╪⌐Vñ\∩Rc·;G5[¬\Γ\▄\┬|Sv│A\╚∙)N\╔╪╜K\Z<î=\⌠╧▓~a╡\φ√>ºY;ò\╒*F┤m2>\╔\δxoXi9?å3┤aÿD\Z2û╡\├A\╚by~⌐.\σ\⌠_t7zMR₧*î╜c1gÖ¿K╟┤2ád [u*╕8\┬Ek\┌╒₧^^\∞L²Gp\╚\≥O\╘·9║\r)\╟·\▀ \0╒Æk╕\τ\Σ\Γ\α \0\÷┐■ú\≈M\≈ª╝H\╔\╬síÅY┘░s\0HÇ\0\"I\┌6{╪ñ[╪½Jò\╠@>~6AI\'å\Σ\φf╥É╖ª;Ñ0\⌠ƒG`\╩\┌fï▐¼\╨3╨¥rï²\≈K¢│\╒S\Θ&╖Tƒóî\εN┤\╘c╪óìSMÉè5\╫2W╛\╓\ZCX┤Snn*äK¬¢\Ω╡\φ\εæ\δ│*å\┬\Γà\Z*\÷á\δ3ù+*₧Åª└I\Γ╢\δ\≈╔â√Sf\÷\∩òJÑAb1░@áΦ½¢°\÷A$\╟æB╤┤\█\0v\≤\≈éÅV\Φ\╘2OÄ\σ╝╥⌐|╝%\nmÉ\δ\▄┴8p┴Pôóü:₧Φ▓»+6╬ü{äù`┐y-XPu\φ\╚h$5ÿô\╬@\≈à \0luw║J`-j%N}V2\╧\█`~Y\σ2¢u\Θ\δ~²J«4\Ωj¥₧╕yÇ;rR~ç\δ\σ\▀\≡▓z╡«░»ª·9 \0O\µ=dmé£\µ░\╒#$▌╝\█}Æïòb+Ö\═\n\╠°E▒┤A0vÑ\Z\─	/D\╙z\Θ>╜+\╩╡\┬**4\≈\ßº\╚\Z\Ω╢2╬ò@\ß¬r╩╖U⌐8Æ&w\π│>\≥êW>Æo!\╘c─ÑIå\0\µñdOz£╝zZ╛Ñà·q\αº╙╜¿v\≈º¥º┐┤\rVJTF\n└æ\r:1\α\'.yïDÑeP4C\╚8⌐5.\╪\\eÇî\╤\█\≈:╖zUè░@\╪T┌ª├ü?\Θ┤6╤»N│ÿ\╥$ë\╟jö·┤¥L<î▀ÆZv╜:\ΘN\≥Ü+ö`bBû\┬C\\+JI\πh/ñ\ΩN4▄º2új7Y⌐┐i3\╙\─\═FZy\≈\╚_\╓NcNvM<\±\╔^\┘8RºV⌐8åÉ9£Ä¢M\0\0\r\0ü\α2┤EP\0£\█Kk\─[Kgålºd╢Y)H1\╙5√\φ\╒\r%Å\⌡│\├°ìè4C%«<Uòtj\÷·!╡\╦h░5@=û(\n \0å?\'4\ε╡■úKºh┴RùÉ└╤╖┤╒»\÷è3\÷╡■$Qe\╞)╢G»\┘Dv╢\≥┐╓êVì\nì,r\─p\╬C2s£\'╡\┬\╥pkvô=\╩;^\0{\╔└@\∩\╟\╥┐\Φ\⌡╣Nö>╡Q¢¼╝æZ\0<	▒\╬f>φÇ┤╡s^\α╢~V\α7>\÷#\▌L[\█5║░\τ|\╞s││\╬Pùº¡\╥jU\╙TÜuYù9=[⌐q\÷r?\─+\Φ√ê╖\╫\'\Θ °\≥T\≈v²e╔ª\Z╗\\G0\'~\±\Σ£7{j\nö\╤\µdg└\╚\╚Θû╜\▀;]Taiä3M\ß\φö\π>╜z°\┘	\┼\▀\█\╦úKcp\Σ\0╣¬\±>\┘P2\╙1m┤c$\Σ\'╣-╬å`┘Æ\Z3\╠\≈cüD\▌·ΦÄ½\\é\Z╜ oPr\╥\∩K\─vH\┬\n`\"3░M\r\"·7å¼ⁿ«└\∞\├b:╕░Ñui\≡\±h\├n?£A\┼\rvf\⌠é╖RfMQH\╬r:╖╞╕│∩▒╡A&;P=/òñ¥É8â A¥¬Qy¡\÷èy¡Ox4╬╣~┐\╨@I\╠┼ì\┬\≤ô,\Σ«\╦cY\Z°£\φª┤JUCÇ3ü:\ε₧\≈=&¡O	4\▄\µº\┘p\Φ	\┬Faö\δ#Äå\╒\⌡¡\┘X\Ω£1\n╞òg\╥cj╖æ\µ?Q\├b_àjwFⁿsxh\τMJÖ \0╕\┘e¿░òFû9\α\∞┴\δ\╞G0┤T\Θ\┼}\╪V\0▓▓╫ª\█Z+\╓\╥\┌\0t\┼_√[\≈%!\≡c·\╪\╦C \0óyö/Ñ\▄Z\±\╦ⁿP\δe\╓╬í\τQ╛\αû╜R=\≡\╦\╒n\δZ∙n;\⌡V\╦\╚Q\╬\╩Æ½»ozè%\┬sG\εÜ\εç\╓\╨δêù╝▐û\∞	ÖZl@ ~g9┴√úKT\▌^ÜweÇ\α\╩n=╣∙B╜\╤V\╞\τF2½│⌐Uä \0htn\τçm«\▌Z*áe@@1(\╚H\σ`>h°é\π0ç=6\∞áRòp«╞â¡G└╕çRc\╞FüT▒\≡\'¥ºZ╒ìzG\'é;vxªjQs╡*Äÿ\┌;╝B\n\\v\╒+╘╗ƒd£T\Σ@4\╪bºûz\╙*~\╨\τ6:\╤\≈\≥\▄<ƒÖ╕;ÿ\≈+ötèº∙]\ßª╘¿¢╗\╟aæ\▌┴?U┬óH\0\╔9\0<{╜w\╧4\╔\╔PR\╥┼ª]ù?\┬I░wO\δ█ÿdh\╬\≤P`n\┼	√0O\"I:\nW╝-¥;ÿ\▐y╕²┐à╫¿┌âN┘«n8\╒wpkG<N\n┤╡\ε\╥ì{Ä╢1½╓╕┤╩ª#\∞╗▀¬\╨\0ä╛┤║\ß\┬\ßJë\╚I¿TgÉ Fnàó.:\┌,k╛áÄQÅ(#\≥ü4\⌡/åuKü\⌠;P\╧H\µKTó\⌠\▀hú\≡ú1▒É \0-4U}*\φ}9\π\▀z`\╪[c√Eµû░\ß\╫└à\─=\ΓÑ¥\Z│\╟\╤%\∩┼ú<=Q+rv«/\⌠?gQ	\╒\╘É6╝▓#èÆ8\╪sH<╥¬╫ì\▌°ó]J%º)\╟|G╕Γº╜3æYJ¢│¢╣Rtg=s	\πÖ╫ê \ΦmMz\µ╣\┌\φ²\╪·+Js\Z\Z\φÿ~QB╒è^k+ib\╩\╔KZ\∩5@¥öÿI&ª\╧∙₧ƒ& \0m£\Ω\╩o¡╥«\╒|½\0\Σ┤\⌡gés╫╗3-╚úÄ \0▓\╙N²V \0oæ*│+Ä\╪╨èî▓g\▄G⌐╡\╦v¬zæüg╛^▄¡à1rƒ\÷░\┬\▌·ægYâüUw┤z√w\╙æç1Ä\≥B/Ñ\╧E+Ge]╢Ü╫╜¡gjUóòè▌ò^ÑWg\Ω\╓Z\╩\╞8\╠!\╒k=\╫5@\δv\∞ûK«h\╓X\█╨ü¬)âê\╞HÖ@Ç║-]⌐Ñs½~k«4zå│\╘,\╟}¥ \⌡\⌡ì=îL@\╓Eª\\╨ºBû ùn.\═\╩\╦\Γ\ΩI{@\╒\≈Ü\Φ/C┐B█å╧«╖ü~╛_*Rv#¼╝¼+\╥	\╒╓áîi>EÖID0Dâä1}_ûaeK┌ò00-╗\±\╔O║l\Φδ«ó╡ij\▌\╓\0ùó\"D\ΩY\"W^#ê\"^ë╜°Z\▀7\╨\Φ\ß╕\÷m\αâ║Gó\═m@²V╦ÿr\╟ky:;\αíF\π\∞┌╖·\╘\Φ┴\╘«\┬}ÇG%²É8\╔\αñ\╪\╫I\▐6╓ësO\╠\∞\≈\Σ>╦É\⌠cC>\≥\ε*L╦ªq3âq\┌q¥▒₧a \0\Γk\\ì\┌\≤w╜▐¿W╜9╗\⌡T*ÜT╛⌐B£éBîL\╚╞ÿÉ\╩;FA\∞Ç\rh\╟V\Zæ8\α8¥╛╥╢\⌡\Zën%\█fp▒0ä\▀G~ë\≈ùn¡zöv\╒{║]\┘i3U»x¿\═Q\╙MN\'7-*3\råu\▌\ZV┌áîN9}ïB\≡e╕+Kz\Φ)\÷n╧¬\╒où¢\φzòn\╠\∩x¿*\nnê\⌠\╩Ql*┬ô=B\╨\╥f\█\╤UG┼▒á@\╟\─m\εA\▌+¿k\Φ\Ω\ε└jÇDpp╟Üå\∞\Σ5k\▐ ╩¿DQªH\n▒\π½\Γ\ß\┬\╞\∩ª\╬l\Θ█╡«╠ìb8£Géìl¥▓\r²\╧vY\ε\┬9r*c\\■cTO╝╒ìg\0\µ\≥8½7╨à9j\┌\Σi»tÉX┼ét╦╛fÄ\═\Φåⁿä\±\⌠D=\╦\┘P\≈¢\─\σz¿*G\0iâHGqE╛\╘uN╗┐òp\╫N;¿\┌:Q┴x5▓│¢%:¢╢π₧¡╝>,╢`Su>Æÿ7dbë\Γ[\╧>v}\µ\n%/ÿíKù╛Tì\r:G₧XXyÅ\┌┼Ü\═\╧\∞âzAs\╘\╫cAong\▀?}èòVt(■\╓>i\σ\ε¢\÷bJ¡y╫ª\╟4\╚\─x\ε\εR²ÅI\Z\ΘyKúåu\┬K) ┴&\╬╢à\\æ^ÿ\╪Cº┴Y[\0\Ω5·å⌐öª?ª\µ\⌡╗│C½cé\∩V\σx¿\εquW\\j╡¬1\╩E\Zn]\╠*▒Ö6\neWÆHô¡\Ω║=«½\ZD\rXüû^\\ò▐╛åo4o¡webÜÑGªB╜%*al$åG▓cÇ\╥╞ö\Θ9\⌡\┼væ½\─î\'|¿n┐e:«·\╞8£\╞²╙╖┴tC■[¬\╘v ¬\┬\r\≥\≈x╝é~²5aBôâ\┼^¥ \╩g5 ë\╩┴7\⌡5\δ:6\µ¼δƒáìôîg░₧ò£6¡QôV\╞▌è1\⌡T╓ƒX╞ú└\÷ÿ\±\≡└\╚\πRm╖\╫uH$└\0rHe&▓u@d\╞╙┤\≤*¥\─Sp»¬\█ S*\0]áí]░ç¬)╨¼.\╘\ΘT┬áIÅuµê¬╓╣\┼\█\╞\╬xJû0ñ\ε\╠w	\≈\α¿>\φ_\∩╘⌐^*\▌\Ω╫ó\╞)ÑRÑf¿JSIB\πlòÅd\≡£V┐&òCXræ┘ä\πÅ\r\╔A\╠δ⌐░I\╚└\╠\╠a«{ \0▒₧₧╩║\▌=¬ì\⌡;í:É°W¼rLÆT+┤Ö$Äf\├.\"\ΣT)\≥U\ZFô.(Tcäâ│~#▄òm\Φ \0a╡\Z\≈¬\0\ΓjO╘åY\φ2╗¬ë2\╟Q\▐O;t\Zù\0█▓⌐\▌>\÷ _ç \0è4ås\╚c\Γ6\┬y\ΘºpVß┤«\ß\0	Y)╝	Ä╡WV9bn\▀·ª5ÿZ\Φ╫íQ«\╠{\nÖª\φâ╟üü\┌▄╗┬░]\▌\n\▌\δ\╘\0Æ\╬\╪G2ö\┬\τ\≡²┼┤│\⌡« \∞\0+\φ\═[pF\┘>²∙⌐\φ\├nRºNÜ1)à@8╒ô1¿ìdδ¥¬\╦ë*n░1\εOW=áî2`|6ZFac^$döc▓R\╟}\╔\┼\█b¿\'	X\╩&u\≡▓^\▌T√L¼wéº\┘?à╖OôP|Ñ1nu_d~i\≥>╕\┘·│ÜàlvsB╬¢\╠_?\∞S\╦╬º?!b²ì╖Åó\µ\▌5∙.(T¥Ä├┤\Z╗P²z║NF\∩BóÄ2»YOål3\π[^üâ╣eúàK<╜├▓\Z|\σ>\─z#╫à£\╒Nî┐E/\▄▐ô\┬\╥k¡t[\═╤ò\ε\⌡)─▓#\╚z╞░H└\╨h\┼\÷ï\\j\╤?4\Γ7²╖ú+-&i2░üU├╕\σ#v\╒\Z╛}\Z/\╒M;╜\▀i\╒mÆ\⌠\≡╙¿\╘.\⌡/\╫{¡I\┼wí~z\δYS½=Xf║U¬ê=ó²Ñ°╟╢Z\Θ\Γ8â╖\╩#æFMe\'₧┤╡Ñ\█\α┴¥╕a\╟8¥è\╒\ε╢┬ívúJ\∩E:4)Ñ\ZHó) ┬¬p½{î\Γ3Q\▌$\╔N│mIHX-O^l\Γd%D! \0M¥ìúvòM\┌\≤w¬╖╦ò\ΘW]oöº\αæìºQ1t┘ûD\┌E\nåô╖é1	\ΩO\╒98A▄½^\δ\⌠|j\⌠»[ZÑ╬ì\╩\σ_\δIr╣\\\Ω\▌\╫im\═:╡║\Φg*IaMUö▒\÷\α4\▄║òíìÆ\πÇ\╧$ó\┌6\╠{⌐Ç\┼─ÉHq∙N\ε$ⁿ\Θq\∩Lèú¬█»Q3P┤Vc\∞\σ.\0I\╠─¢\▌óEk\╘ ║2\╪U■ö5½D\┘·╖æîF═ç╣@z\n\┘²~╙ëƒ\φ╞╜C\┬i⌐¿¬rëg\╬yvr\φe3JT╢-╝ö╬ìiuv\╘vz│\≈> \"\╫\╥\τeî7\nágN\÷)└╘èèZ┌ÿ\τ╦ì¿t└ºU\φ\'6ƒiÑm¥Vêü√¢\Γc\╒wfÑ\═CåÆ▀¢6l°\÷\╔\▌j║ñ\▄W\├74\Φ¿\╦[gU\'\σh\'▒ín\▄}\≥k╚¿Y@└D\ΓhGD\┌NÆ▒mín⌐ÖJâúZy·]╡K\┌\ZZF[Ä\├;Bq½│«╧¢RPyüƒ╜`┌é¥\Φî\╚G┤ôÉ+]=▄ªúU½Hk\φ╩ü\▐Dy■û₧\┌\µñ`╪½\▀l\╩R\Θ\╒▀îçú½\╔dnr?[&«\─\≤HO[\╔²\╦\δñ√═ôO\ΩupiPm╪╛└\\└\═\╧.6ÿ\÷ÆWE\ß»c9\Θèⁿ\r\ΩAƒ▒º£╚£Ur\±▒NÇ1\≥#Ç║pC╛√ \0ⁿ¬╒╢╢┴M▒I\'*╖▐òÅG_+╗W¼nⁿ}∙ñh╢╕hùF╟â│╡■░\r¥äÉ\ß)å\ß\εm+\▌\Zèìé\±JúH╩¡:è«\╞D¬▒`I)ªÖm!{R\┬\⌠╣óZ\α	a▀é\Θ\Z>╥ò■Äª*■\▌`\╠c1\╩æû\ΦD>ë.ù\╩,\≈j╘ÿ$\⌡┤\▌{t\├êí╞ü\Σ:å\┌qd	üW}qB╣\δ⌐fG\╠|√ò¡ò╜[zfòB\σ#h<\ε\╤é,]╙╛}zïU;\Ω\'ëJü▓L\εM¼Y\φªê1Γ╢┤V╣z\σ6\╔N5\≈ \0c^\∩w₧⌐à*CzÇó3╖╖P\rR2QåW\÷ûM»\∞\∩h┘░\╘8╝\Σ└<º\╤D╜▓⌐xZ\╔\rª1;d£Çp\▀ô₧HY╝[9(\╓eRª:\╬5\\\╦3■R\╞)ëÇÇfflIí¬╘╣+T╠ÿÇ«\≥à║EFò¿úAÿ\'ë$─¥\τ\÷D=·3\∞$·\╤*;4\Θ╘¿u╬ÑWI:ô\█°r┤}8u)5¢\╠\≈):╞½\▌P\∞\0{\ε\┼w\├si\▐^\ε╧Ü\▌\δ\╨\\í\Ωó:$\≤\njÅ\╞\≡░[>G\Γå▒\╘,\├\τz\┬i╡7V\n\╩TÉ\'\\▓ë│\╘\▐\µ╝=╣â*┼ú+\╨u}.╘ôv7~ò\Zf¥3êôÖb1ì{▓\╨go«¬];Y\╪aé¡╨║\ZÄêÑ\╒SôîÆs%,¡q`\'Q\▌\δ╫¥çn\÷ó\╓\╓i0á╜7mFJtTdîN.! \τ1\╧\┬\▌ú\╘\Z·Å;@╕°ÅR\┌┌ïG\╨\τm\╪\'╛GHü▒6\n\╤⌐\╧∙XY\∩.]lZw¼Fºç\Ω,¬_PM\╓0\┬F\Σ*║U\∞\⌠&\╓\╠\─!½ô¬fP╫ñåè\≤ûtô\╦7\⌡\πb¥N½\╟\╥\Z}chG\⌡xΩ¬Ö\╥.\≡a\█wcá\Θí\∩╒üÖ9H\∩╓áèî£\╤êñ╩¬▓?\▄vnxrF\┌:\0<g,√╡\╙> \0\φi⌐╜	₧\▌\⌠níN│^⌐╕\┼àdå\÷X\⌡¿\┼HåÆr\Zk[ƒtÄÅ\Ω1\╟h#╗∙]\'úW%╢\εkNN\≤\∞Äf\πY#	Z▒ùl\αs╦╢áâ\Zv⌐\╔ⁿ\\\├\╦w\"\ßQ«\╧XÄ\∩\╩√Gk\φ\╙tÄ%q¼s\┼O\≤`=\╓█ñä¥@O\╩A\≡\≤ⁿÑ4\÷Æ0╔çôF╛ª\╔lâEälIj\φÜi\0╣f:*╦╗G(₧\≤\0s╢`F¿N\nnqÿ\⌠+\╦R│iL ⁿU\τ\╠SBO¢THⁿ6Säñⁿì\╠\╧/╣√/¢CvVá\"ú\╘`┌à=Xa°[S\─\╧CûE=Xm«[\⌠ü\τµ¬»K7\─·\⌡|\'!PRrñè▒·w|O\╨t\⌡mA\▐I\±\\┐ñ55\ε\α■\╨\╤\▀%~èUQì\±üªà/ü¬\σ\ß\╓r\╫+P\⌠à \0¬\╞n\╬=\≈G\Θæl\τ¢╜░\\g\╦^╡à2\╞\±Qåï?╡░\0sZI½\╙C¬ì3\µ└\σl╫â	bFI┌¡2\╪i╒åvC\ε\≈┤çS{[¼\µ\ß╜Bº}B½·╢╜Ñ█ç\δ²\┘\┘a\╤*¿\╬k└ëæ<Å\∩ÆX\≥\├,$\nEKk{ü½]áëÿ 8HOg+0ö¢wòfôÄc\⌡│ö■áÜ¬%ä!╜\╫d£┼╜\╙#┐\├_6▒c\α┬á½GX_:q\┌MN\⌠╤ª}\φW\÷\Γ>V;\╨,╫ª\≥w·!-0▐»P\σ\▐0¿\╟M{═çhc\πH\╥`─Ö\n9°H=⌐\╫>Y\╚\╥R░;Ç(│A\╙╫▓#8\α¼\┼-áHü\├SÖ∙╪ê4W4~│Llù\Φ═╜t\Θ\▀\n╗\δh▓	0ò\╤\αpÉ H&└╜(ñC)╝l\'\─~\τE£\\kSî`\Θ¬\█\Γ╖>\▌{╫à▒bm\█[╡B╝u┤╓ñå`Θ¿å╙ä\╟9╢d₧ºU\⌠■ô	e\╥\Γê0¬¬»%\0╝\"|L\█\Γ\∞Iò╕[mÑ╡)\╥F¿\∞)é\∞NüW3\≥╦Ö\╥\╪R\╪\┬\≥\Z3+ƒ7²\τδÖ½\╘g½₧G│2\╚\╓B3i-\█,m║╗zl\▄\╤\σ\≈\\sI\╫5.\Ω╗·ê\ε\├\╤╛è\╘»╫░ò\∞╘ó\∩ΩèƒÇl\r\╥û\α╗\⌡\╘:)p\╩Vz»ô&{\π∞Äò6\φz&└<D\τ\τⁿ¼1¬\n7eÑ╜\╚&Ö╟ç\┘+╕t⌐L√k\Ωr\≈ⁿ╡▓M▒&«ü¬>â<\≡√⌐-\╧x)<ae2\'3ä\ß=\╟├╛╠ûÉ¿j\█UÑ:\φ>¥\δe\╟dRV─¿¬O/╙ù|kg^ú\─9─¬z66\⌠\\_MÇ\≡\∞K⌐┤ì;\∞┬£│f╢,I»\n#?\█╫╛\█b░ëM═▒r\≡ƒq\╧\▌·∙\┘▐▒2iÆú \0I═¿?\⌡*\╩\⌡iJöR\Σx\═]}¡╤Ü\≡Ñ\╟kÅó\τ=!:╖\rª66{\╩\τ╛■o¡x«∙\τQö	ª; 7\0∙q6«║~╡g₧(\▐═╜U╜6m\0x\Γg╡Z\╠\█E\ε\╘£┌ò6<\'░3▒ò¿ó\╟pÖ\Θ/╙╣¬\╤¼|╤»\Φ\φ}F\┌4)║åZ\╔^ë0GTXk\╞W\─k:\╪cñ\⌠ª\╥w8+■îU-╣0i\≤]=Å▒\═!à]Ö>\Ω╣\─S╕?╡çÉbc¥╣B\Θo~╛$c\├\∞£φÆÖ^ïd,^>╜z²\⌠╢╝\╞\█Xá²#1K¥\ε╜S=M┌╜Eª╣\"IÄ#>█ÄaW8\╚]&=úê\≤RC\┌7┤√\┘┴s\╦a6\ZT\╓\0\├Jÿîüâ,▓\Σ2\≈ÿ¢z4G╦Æ\αò¬\≈kg<ò₧·mON\ΩM∙Ñ\δ/\╚\"\▄╟ñ\╠\∞x╚ùx║Fü\Θû;0\Z{w+M┤.╦ä\±r#∙G\╩┴AçÖ8áÄ\≤\εò\ZÆsF$\÷ù\ΣyÄyZ╥¥G7,æMÅI.-ç╢> \0\σCo¢ \0Léò¿Ç3∞£Çú1á■\≥[Ræ0Åoi\╥r5k4\╙=π┐╡)\┘]:▐«≡╡âºséD\Φ\0\αO<\╟,╪╢º\╨AVU║+i|¡\\\╫i(æ╗┐H;│└h\ΦAÉ\╨\ΩDëêïW╘▒{J\n╝\Φ}\═\╘\╞7²\┬0ij\╒\╧╓º\⌠\σ<│╢\╓╓ì½ºN¢\╘sà)½Tv<▒\'┴A?\╓\█h.03+R╣]\⌠î\█U¿╜[\╒\Γ¡\φ>╖Mgx/╒½;$(\0¼P╖m▓½N\▀GæL²\╥½╖\Γp\\╩Ñ\▌i«0t8`\╩wì\σSÖ\π\±░é\Φ\'Uî\Φ╖hM╥Ä▓»,\╤\╪äyec\▌.╢o	+ÜΘ╢üv∙Ç|¬*\⌠S╜┐W\┌{5°\αª}úÑ*¬{*	ê\╦B\0\φp6ü\╥*e\┌>»=\╬\nWF\π\πÿ7é<¬\Θ\╠\█t\Ω\0UåbDA\≡ ┴\ß\╙&\n\Ω╧ñ\µfä\█1L»à¡▒\┼b°-ÿlX░⌐xULq\╧\╫\Θl&âI8*\┘\⌠\┼\Θ\Γ\τCg_nbák\═\µ\δVé\╥C.ó¬2\π⌐▌á\╬d\Γ0pâàè╠░ \▄\╥¼\▀=\▐ⁿUïl+\Z+åÆ\╓5─£å~ⁿBª[ \0èì/╚æö\Θ╙É²²\n┴\r╗\▐\⌡\τÜ\φ½\⌡rÆÅƒ\≡\÷▐ƒ\φwÜL└Ü┤δ░ê.\≈á ~^╕\≈£τà╣ƒHÜj[2¿\▄\'ƒ\≡║>ïhÑp\÷HôNÖÄ\0╝\÷½\█~l¢£^┐Ks\αèv \⌡\÷»═╛~│²\φ`vö\╨2¢\Z\≥4ƒ/^6H░ÿ\█\∩▀╣Iowäa¿ \Σ=r\πg\0t╩ôBµÑ╗╡Φ╝╡\█┴\╟\≥á\█có█│\╔Fz-Öe[=.cx╘ïNe\▌F\αq.ïú·w{@\Ω▄å\╘o=┐½S\╫p░\≥\µ`$╢É\Zƒç⌐▓âIJìêK\╙\▐\÷+RíqV\∩\≈äáfr║S=u\Φ₧@\╤RÆrû\╘\Θk¡@Ü╜a╔Ç╗╖& \0\▄Bçz²JD\▄uq\πƒ(l₧\σ\╠\∩ªIK┤6æ\╔\ΩD\nz\├QN\╩0╚îLñ8▓É$£╘ñ\Ω)\┌O\═\∩\≈\├vr¿,╡j╜\≈d`Hcv\α>²╨½╕\╓#S▀ù/u¿_SRI¥╚Æ¥=r\Z?ì\Ω┴tEW└3┴Q\╞\\Aåÿ\╘If?\╨\╪╧úò\φL\∞q\∩8·á^û\╥\∩â\┬Bƒ\ε\φ\ß⌐▀╢ul\╘S┐\▌▌î\αâûSï#ÿ\≤9X\ΘÇeTpT·\π\πXA\÷WNvû\ΘR%Ö&ôÆe⌐üI╒⌐₧\├⌐0	\Γ\▄ⁿⁿ╢▓6╗åt\╒{Ñ}óòTf{Fô@L0t9²\╒)πò╡8L\Γ;ô└╙¿b\±\±└¿\τ\Θ5wª\∩NÑ:í╤è0\Ω\├CéDJT\"&x{9\±¢N╬│\┌┴ç\╩\"╢\Φ\═\▌\▌!Z▌Æ\╙0dl\µF▌è?╢╛ûk■▌ê╧┤\∞ö\╘D╬¥al\⌠	<\⌡\"M=X\Γ`j\÷█á\╫oT╡ú<\τ\╦v\╘\0▀ƒÑ╙╜J½ï╜6}ë+Qç.╡ü`\n\≡UB5mûì\\g┴\Φ\εä\█\╥n╡s¼\φ▀╖ä┴╟╜Wnæ╢Ü-£▐úî\╬l\╬\▐\▌B\╠q\'₧│>┌ì3qI¡h¥f\π╖<\π\εñt╬Ñ;\r\rRò6Ç\╥╞ì\├ûX9⌐^└V4iô\αRp\µ*\╠s\≡\≤√└₧\Σ╪Ç9/\0\╫?¿\ß─ó\╨yö@«6\═\µ\ε\─\Σ\▌U\≥àfUl▓■\╤I@V19δò╣6Æ²J/;wxyN\╧w║\▌\0]úic{╡G■8\r\τx]┌¬╞¢\─J0ëë\╚\Σ╙╕■\╓\nlJ╛á@¿\╥L	\÷¬\'S|»WZìMk╒╗2û¢₧\╘Vd!Z&ì\≡vé┤√N@8╡╦⌐7XA\Γ▀╢\╚\╧bε╡┤╜\⌡╜\⌠[T╬╡å£Dⁿ\⌠væ60Ö▐Ñ¢i,-\≥ìKú6A\╚\δn\∩₧E+S─ñ241hf¿n\├<\≥├Å,q\┘;è╣\ΦàGMK\né¿\╞G\╥\±5.S■\ß╡i\╘P\╘\▌j!√\╚┴ù\┬DÅ\╥╬╡\φxB»mV▄ÜuZZwGÿ■V\▄vqC*\╩Tp|9·\τ\σ\τjd\Γe\┌\╫NYⁿ\'╫╛\╧4\αSîv⌐\╟%\═/ÑùIòj\φGT¬Q.hn\╩Uê+P\ΓóYNî\╤MäeÇ■+u«ï┘╡û«¼\÷\Γ\π\α▄░\τ\'ÄGñ\╫FÑ\├(0\α\╤\╦~ v₧*¬\φ*╪ÜújXaÖ\╠\"Ä\╚\╩-5\╥ÆFp	rúK\⌡\δ?\Θ<ä@RÿC(│\╪\╠\╔1╪í\█╗rNé{│\╩w«\τ5I\┼\╙\∩b;╖dbG╝Ué\Φ&\±4½iò_<\╨k▌æÅ>V\Φ=$╨¿6kzÆ\⌠²\µò┼╗¢╡Ä₧\┬#║Oz¥\φñiáVA[\═ûƒ▐ª░Ü\Θ»-lEñ\ZmPI\≥B¥╕q╛f╢\'░mzƒ%\╒Un1\┬}∙■╢\≤\╓b%wâüI╢¿Üo▐º\▀╜hë)l0\\\≤\Θ\╦{\═\┘\∩ò\┌c«¼TÉT▓ç`æ#1ª`ü\µ`║┌░Ñh\▄\≥ë>\╩\⌠ªé╗íií[sPÇ\╙8\╬2|N\φ\Σ\0â;»\╥@╝\▌UF$\"i\╒Yaä\┬\≈û:£åÅ╖\"╝]û\╙míÆ\α1q\┌⌐æ#r┤╨ÜQ║V═Ä\µ²\α\πD£\÷mÉ \≡[\╞\╥#L\≥ £\≤\╦\╦O\╦@-«░ócDT\0║F2=√\∩B╜·█¡R▓¿pBDi\╠I\'î\Z\σ₧y\┘z4\δ\╫mGm v┐\≡╝\≈╙¥ /*╛ò<⌐┤ü┤Nd\╞\╞úª\ΩQ\├BêVuÆ║┴\Zτ₧û\εî$┤f╝GÑ[t\α\╙\≥\╬x\≥9\≤\╔>Å\█\π\⌡Mó\╒%ÇÑ┤i\╓*ª:╚╝┴$L6\╞@#▓\╞f^└û¡¿^\█\╞E\─s\─\÷IWf╜¥[:√\├Zy8\α	à\┌m░\αSs\├f9A\╧▌ÿ\ε╖/HEû\Γj┤qjä\φ«Ö¬\╦╤¡Fì·\ε└ºyRY1½«&Ñ3åFRHì\"\┼\╞╥Ö\0╢Zx}ù¼-║-n\µ6╜╗\▀oW¡LÇ$2╧Ñ\╪\π▓%\"╣lì¥X7╘»m│\▌\╔\┼p\┌T║Us└V3K8#\φ\ΣÉb╛òF\Γ\ß¼7╖\╘[{k}Dçiê`ê»oàVìñ┤ⁿ\▄p0q<Ö╢\÷\∩^.5Víx\┘\╬t╝▄ïT╣V╚ÇM4\╚#\┘	Qÿ{X@ôjw[┤\╤tNc╢r\▐qîF¬åPíL╙íUù\r \0ùZYæ░>$m.Ä¼º²Å\╙=·É=m4┐Q5\εGU ╓í¢í\τ\┘\0A3¿╢SuP\╨jG1ç²º\╩PU\≈E¼\▄M╬á\≤ôk`\╙²»\╚\∩\╬a \┘');
/*!40000 ALTER TABLE `files` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `folders`
--

DROP TABLE IF EXISTS `folders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `folders` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) DEFAULT NULL,
  `name` varchar(255) DEFAULT NULL,
  `parent_id` bigint DEFAULT NULL,
  `user_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `FKqcp836dgme9195j0wy9v3b6o3` (`parent_id`),
  KEY `FKc2qooq7m62v6o0c8ptaj3x4cj` (`user_id`),
  CONSTRAINT `FKc2qooq7m62v6o0c8ptaj3x4cj` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `FKqcp836dgme9195j0wy9v3b6o3` FOREIGN KEY (`parent_id`) REFERENCES `folders` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `folders`
--

LOCK TABLES `folders` WRITE;
/*!40000 ALTER TABLE `folders` DISABLE KEYS */;
INSERT INTO `folders` VALUES (1,'2026-04-12 03:43:21.059024','Test',NULL,1);
/*!40000 ALTER TABLE `folders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `logs`
--

DROP TABLE IF EXISTS `logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `logs` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) DEFAULT NULL,
  `level` varchar(255) NOT NULL,
  `message` text NOT NULL,
  `user_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `FKgqy8beil5y4almtq1tiyofije` (`user_id`),
  CONSTRAINT `FKgqy8beil5y4almtq1tiyofije` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `logs`
--

LOCK TABLES `logs` WRITE;
/*!40000 ALTER TABLE `logs` DISABLE KEYS */;
INSERT INTO `logs` VALUES (4,'2026-04-12 06:20:18.170777','info','User logged in: iNeQaH',1),(5,'2026-04-12 06:20:18.307173','info','User uploaded a file: test_upload_final2.txt',1),(6,'2026-04-12 06:21:08.368926','info','User uploaded a file: Realms.png',1),(7,'2026-04-12 06:21:31.711483','info','User uploaded a file: 2026-04-11 00-48-50.mkv',1),(8,'2026-04-12 06:24:17.863593','info','User uploaded a file: Capture.PNG',1),(9,'2026-04-12 06:30:26.447595','info','User logged in: iNeQaH',1),(10,'2026-04-12 06:30:26.580407','info','User uploaded a file: test_blob_upload.txt',1),(11,'2026-04-12 06:31:45.652557','info','User uploaded a file: Realms.png',1),(12,'2026-04-12 06:34:21.103163','info','User uploaded a file: tsumiki.jpg',1),(13,'2026-04-12 06:40:01.118153','info','User logged in: iNeQaH',1),(14,'2026-04-12 06:41:22.198892','info','User uploaded a file: Realms.png',1),(15,'2026-04-12 06:44:01.022726','info','User uploaded a file: skin.mp4',1),(16,'2026-04-12 07:05:26.590695','info','User logged in: iNeQaH',1),(17,'2026-04-12 07:16:01.003782','info','User uploaded a file: gd_ba_beo_rap.mp4',1),(18,'2026-04-12 07:16:30.564840','info','User uploaded a file: 2026-04-11 00-48-50.mkv',1),(19,'2026-04-12 07:19:30.193812','info','User uploaded a file: tsumiki.jpg',1);
/*!40000 ALTER TABLE `logs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `posts`
--

DROP TABLE IF EXISTS `posts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `posts` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `content` text NOT NULL,
  `created_at` datetime(6) DEFAULT NULL,
  `title` varchar(255) NOT NULL,
  `author_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `FK6xvn0811tkyo3nfjk2xvqx6ns` (`author_id`),
  CONSTRAINT `FK6xvn0811tkyo3nfjk2xvqx6ns` FOREIGN KEY (`author_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `posts`
--

LOCK TABLES `posts` WRITE;
/*!40000 ALTER TABLE `posts` DISABLE KEYS */;
INSERT INTO `posts` VALUES (5,'http://localhost:5000/api/files/download/12','2026-04-12 07:21:05.978263','test',1);
/*!40000 ALTER TABLE `posts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `roles`
--

DROP TABLE IF EXISTS `roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `roles` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `bandwidth_limit_bps` bigint DEFAULT NULL,
  `max_file_size_bytes` bigint DEFAULT NULL,
  `storage_quota_bytes` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UKofx66keruapi6vyqpv6f2or37` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `roles`
--

LOCK TABLES `roles` WRITE;
/*!40000 ALTER TABLE `roles` DISABLE KEYS */;
INSERT INTO `roles` VALUES (1,'admin',104857600,5242880000,10737418240),(2,'user',10485760,104857600,10737418240),(3,'guest',5242880,10485760,0);
/*!40000 ALTER TABLE `roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `bandwidth_limit` int DEFAULT NULL,
  `created_at` datetime(6) DEFAULT NULL,
  `is_active` bit(1) NOT NULL,
  `password` varchar(255) NOT NULL,
  `storage_limit` bigint DEFAULT NULL,
  `username` varchar(255) NOT NULL,
  `role_id` int DEFAULT NULL,
  `avatar_path` varchar(255) DEFAULT NULL,
  `banner_path` varchar(255) DEFAULT NULL,
  `bio` text,
  `profile_bg_color` varchar(255) DEFAULT NULL,
  `website` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UKr43af9ap4edm43mmtq01oddj6` (`username`),
  KEY `FKp56c1712k691lhsyewcssf40f` (`role_id`),
  CONSTRAINT `FKp56c1712k691lhsyewcssf40f` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,5242880,'2026-04-12 01:52:05.497962',_binary '','$2a$10$kh.MMQkMFykP4tw9WBhJnuNy/YSyB5jKRblfqRIgsWDHR/X4zjDrm',1073741824,'iNeQaH',1,'/uploads/2973a451-1d99-4b05-ab07-d1fd071995c7_tsumiki.jpg','/uploads/6e0959da-c91e-4239-83ed-326cb4c38026_miniwa.jpg','HelloWorld','#ffe1ff',''),(2,5242880,'2026-04-12 05:41:16.308343',_binary '','$2a$10$UoJqzk9UsrWqU/Gz9prtpOK5oCogkGXTU2wrjl/YMO2dPqgLQGSdy',1073741824,'guest',2,NULL,NULL,NULL,'#ffffff',NULL);
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'simple_storage'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-04-12 14:31:24
