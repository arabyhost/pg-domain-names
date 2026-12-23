-- domain_names 1.0.0: domain names in every alphabet. Everything here is SQL and PL/pgSQL.
\echo Use "CREATE EXTENSION domain_names" to load this file. \quit

-- Example.COM -> example.com, ＥＸＡＭＰＬＥ。com -> example.com. Not lower() alone: that depends on the locale.
CREATE FUNCTION domain__fold(text) RETURNS text
LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE
AS $$
  SELECT CASE WHEN $1 !~ '[^\u0001-\u007F]' THEN lower($1 COLLATE "C") ELSE
    lower(translate(replace(replace(normalize($1, NFKC), U&'\3002', '.'), U&'\0130', U&'i\0307'),
-- <capitals>
      'ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏÐÑÒÓÔÕÖØÙÚÛÜÝÞĀĂĄĆĈĊČĎĐĒĔĖĘĚĜĞĠĢĤĦĨĪĬĮĴĶĹĻĽŁŃŅŇŊŌŎŐŒŔŖŘŚŜŞŠŢŤŦŨŪŬŮŰŲŴŶŸŹŻŽƁƂƄƆƇƉƊƋƎƏƐƑƓƔƖƗƘƜƝƟƠƢƤƦƧƩƬƮƯƱƲƳƵƷƸƼǍǏǑǓǕǗǙǛǞǠǢǤǦǨǪǬǮǴǶǷǸǺǼǾȀȂȄȆȈȊȌȎȐȒȔȖȘȚȜȞȠȢȤȦȨȪȬȮȰȲȺȻȽȾɁɃɄɅɆɈɊɌɎͰͲͶͿΆΈΉΊΌΎΏΑΒΓΔΕΖΗΘΙΚΛΜΝΞΟΠΡΣΤΥΦΧΨΩΪΫϏϘϚϜϞϠϢϤϦϨϪϬϮϷϺϽϾϿЀЁЂЃЄЅІЇЈЉЊЋЌЍЎЏАБВГДЕЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯѠѢѤѦѨѪѬѮѰѲѴѶѸѺѼѾҀҊҌҎҐҒҔҖҘҚҜҞҠҢҤҦҨҪҬҮҰҲҴҶҸҺҼҾӀӁӃӅӇӉӋӍӐӒӔӖӘӚӜӞӠӢӤӦӨӪӬӮӰӲӴӶӸӺӼӾԀԂԄԆԈԊԌԎԐԒԔԖԘԚԜԞԠԢԤԦԨԪԬԮԱԲԳԴԵԶԷԸԹԺԻԼԽԾԿՀՁՂՃՄՅՆՇՈՉՊՋՌՍՎՏՐՑՒՓՔՕՖḀḂḄḆḈḊḌḎḐḒḔḖḘḚḜḞḠḢḤḦḨḪḬḮḰḲḴḶḸḺḼḾṀṂṄṆṈṊṌṎṐṒṔṖṘṚṜṞṠṢṤṦṨṪṬṮṰṲṴṶṸṺṼṾẀẂẄẆẈẊẌẎẐẒẔẞẠẢẤẦẨẪẬẮẰẲẴẶẸẺẼẾỀỂỄỆỈỊỌỎỐỒỔỖỘỚỜỞỠỢỤỦỨỪỬỮỰỲỴỶỸỺỼỾἈἉἊἋἌἍἎἏἘἙἚἛἜἝἨἩἪἫἬἭἮἯἸἹἺἻἼἽἾἿὈὉὊὋὌὍὙὛὝὟὨὩὪὫὬὭὮὯᾈᾉᾊᾋᾌᾍᾎᾏᾘᾙᾚᾛᾜᾝᾞᾟᾨᾩᾪᾫᾬᾭᾮᾯᾸᾹᾺᾼῈῊῌῘῙῚῨῩῪῬῸῺῼ',
      'àáâãäåæçèéêëìíîïðñòóôõöøùúûüýþāăąćĉċčďđēĕėęěĝğġģĥħĩīĭįĵķĺļľłńņňŋōŏőœŕŗřśŝşšţťŧũūŭůűųŵŷÿźżžɓƃƅɔƈɖɗƌǝəɛƒɠɣɩɨƙɯɲɵơƣƥʀƨʃƭʈưʊʋƴƶʒƹƽǎǐǒǔǖǘǚǜǟǡǣǥǧǩǫǭǯǵƕƿǹǻǽǿȁȃȅȇȉȋȍȏȑȓȕȗșțȝȟƞȣȥȧȩȫȭȯȱȳⱥȼƚⱦɂƀʉʌɇɉɋɍɏͱͳͷϳάέήίόύώαβγδεζηθικλμνξοπρστυφχψωϊϋϗϙϛϝϟϡϣϥϧϩϫϭϯϸϻͻͼͽѐёђѓєѕіїјљњћќѝўџабвгдежзийклмнопрстуфхцчшщъыьэюяѡѣѥѧѩѫѭѯѱѳѵѷѹѻѽѿҁҋҍҏґғҕҗҙқҝҟҡңҥҧҩҫҭүұҳҵҷҹһҽҿӏӂӄӆӈӊӌӎӑӓӕӗәӛӝӟӡӣӥӧөӫӭӯӱӳӵӷӹӻӽӿԁԃԅԇԉԋԍԏԑԓԕԗԙԛԝԟԡԣԥԧԩԫԭԯաբգդեզէըթժիլխծկհձղճմյնշոչպջռսվտրցւփքօֆḁḃḅḇḉḋḍḏḑḓḕḗḙḛḝḟḡḣḥḧḩḫḭḯḱḳḵḷḹḻḽḿṁṃṅṇṉṋṍṏṑṓṕṗṙṛṝṟṡṣṥṧṩṫṭṯṱṳṵṷṹṻṽṿẁẃẅẇẉẋẍẏẑẓẕßạảấầẩẫậắằẳẵặẹẻẽếềểễệỉịọỏốồổỗộớờởỡợụủứừửữựỳỵỷỹỻỽỿἀἁἂἃἄἅἆἇἐἑἒἓἔἕἠἡἢἣἤἥἦἧἰἱἲἳἴἵἶἷὀὁὂὃὄὅὑὓὕὗὠὡὢὣὤὥὦὧᾀᾁᾂᾃᾄᾅᾆᾇᾐᾑᾒᾓᾔᾕᾖᾗᾠᾡᾢᾣᾤᾥᾦᾧᾰᾱὰᾳὲὴῃῐῑὶῠῡὺῥὸὼῳ'
-- </capitals>
    ) COLLATE "C") END
$$;

-- RFC 3492, for one label without xn--
CREATE FUNCTION domain__encode(label text) RETURNS text
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
AS $$
DECLARE
  digits constant text := 'abcdefghijklmnopqrstuvwxyz0123456789';
  signs int[] := ARRAY(SELECT ascii(sign) FROM unnest(string_to_array(label, NULL)) WITH ORDINALITY AS s (sign, at) ORDER BY at);
  basic text := regexp_replace(label, '[^\u0001-\u007F]+', '', 'g');
  result text := basic || CASE WHEN basic = '' THEN '' ELSE '-' END;
  first int := length(basic);
  done int := first;
  n int := 128;
  bias int := 72;
  delta bigint := 0;
  next int;
  sign int;
  q bigint;
  k int;
  t int;
BEGIN
  WHILE done < cardinality(signs) LOOP
    SELECT min(s) INTO next FROM unnest(signs) AS s WHERE s >= n;
    delta := delta + (next - n)::bigint * (done + 1);
    n := next;
    FOREACH sign IN ARRAY signs LOOP
      IF sign < n THEN
        delta := delta + 1;
      ELSIF sign = n THEN
        q := delta;
        k := 36;
        LOOP
          t := least(greatest(k - bias, 1), 26);
          EXIT WHEN q < t;
          result := result || substr(digits, (t + (q - t) % (36 - t))::int + 1, 1);
          q := (q - t) / (36 - t);
          k := k + 36;
        END LOOP;
        result := result || substr(digits, q::int + 1, 1);
        bias := @extschema@.domain__bias(delta, done + 1, done = first);
        delta := 0;
        done := done + 1;
      END IF;
    END LOOP;
    delta := delta + 1;
    n := n + 1;
  END LOOP;
  RETURN result;
END
$$;

CREATE FUNCTION domain__bias(delta bigint, signs int, first boolean) RETURNS int
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
AS $$
DECLARE
  k int := 0;
BEGIN
  delta := delta / CASE WHEN first THEN 700 ELSE 2 END;
  delta := delta + delta / signs;
  WHILE delta > 455 LOOP
    delta := delta / 35;
    k := k + 36;
  END LOOP;
  RETURN k + 36 * delta / (delta + 38);
END
$$;

-- The label in its own letters, or NULL when it is no Punycode
CREATE FUNCTION domain__decode(label text) RETURNS text
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
AS $$
DECLARE
  basic text := coalesce(substring(label FROM '^(.*)-[^-]*$'), '');
  rest text := substring(label FROM '([^-]*)$');
  result text := basic;
  at int := 1;
  n bigint := 128;
  i bigint := 0;
  was bigint;
  weight bigint;
  bias int := 72;
  k int;
  t int;
  digit int;
BEGIN
  IF label !~ '^[a-z0-9_-]{1,59}$' OR rest !~ '^[a-z0-9]+$' THEN
    RETURN NULL;
  END IF;
  WHILE at <= length(rest) LOOP
    was := i;
    weight := 1;
    k := 36;
    LOOP
      IF at > length(rest) THEN
        RETURN NULL; -- the label ends in the middle of a letter
      END IF;
      digit := strpos('abcdefghijklmnopqrstuvwxyz0123456789', substr(rest, at, 1)) - 1;
      at := at + 1;
      i := i + digit * weight;
      t := least(greatest(k - bias, 1), 26);
      EXIT WHEN digit < t;
      weight := weight * (36 - t);
      IF weight > 2147483647 OR i > 2147483647 THEN
        RETURN NULL;
      END IF;
      k := k + 36;
    END LOOP;
    bias := @extschema@.domain__bias(i - was, length(result) + 1, was = 0);
    n := n + i / (length(result) + 1);
    i := i % (length(result) + 1);
    IF n > 1114111 OR n BETWEEN 55296 AND 57343 THEN
      RETURN NULL;
    END IF;
    result := left(result, i::int) || chr(n::int) || substr(result, i::int + 1);
    i := i + 1;
  END LOOP;
  -- Only what this file would write itself: xn--example- is no way to write example
  RETURN CASE WHEN @extschema@.domain__encode(result) = label THEN result END;
END
$$;

CREATE FUNCTION domain_ascii(text) RETURNS text
LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE
AS $$
  SELECT CASE WHEN name !~ '[^\u0001-\u007F]' THEN name ELSE (
    SELECT string_agg(CASE WHEN label ~ '[^\u0001-\u007F]' THEN 'xn--' || @extschema@.domain__encode(label) ELSE label END, '.' ORDER BY at)
    FROM unnest(string_to_array(name, '.')) WITH ORDINALITY AS labels (label, at)) END
  FROM (SELECT @extschema@.domain__fold($1) AS name) AS folded
$$;

CREATE FUNCTION domain_unicode(text) RETURNS text
LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE
AS $$
  SELECT CASE WHEN name !~ '(^|\.)xn--' THEN name ELSE (
    SELECT string_agg(CASE WHEN label LIKE 'xn--%' THEN coalesce(@extschema@.domain__decode(substr(label, 5)), label) ELSE label END, '.' ORDER BY at)
    FROM unnest(string_to_array(name, '.')) WITH ORDINALITY AS labels (label, at)) END
  FROM (SELECT @extschema@.domain__fold($1) AS name) AS folded
$$;

CREATE FUNCTION domain_problem(text) RETURNS text
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
AS $$
DECLARE
  name text := @extschema@.domain__fold($1);
  labels text[] := string_to_array(name, '.');
  label text;
  wrong text;
BEGIN
  IF name = '' THEN
    RETURN 'it is empty';
  ELSIF cardinality(labels) < 2 THEN
    RETURN 'there is no dot in it';
  END IF;
  FOREACH label IN ARRAY labels LOOP
    wrong := substring(label FROM
-- <signs>
      '([\u0001-\u002C\u002E-\u002F\u003A-\u005E\u0060\u007B-\u007F\u0080-\u00A9\u00AB-\u00B1\u00B4\u00B6-\u00B8\u00BB'
      '\u00BF\u00D7\u00F7\u02C2-\u02C5\u02D2-\u02DF\u02E5-\u02EB\u02ED\u02EF-\u02FF\u0375\u037E\u0384-\u0385\u0387'
      '\u03F6\u0482\u055A-\u055F\u0589-\u058F\u05BE\u05C0\u05C3\u05C6\u05F3-\u060F\u061B-\u061F\u066A-\u066D\u06D4'
      '\u06DD-\u06DE\u06E9\u06FD-\u06FE\u0700-\u070F\u07F6-\u07F9\u07FE-\u07FF\u0830-\u083E\u085E\u0888\u0890-\u0891'
      '\u08E2\u0964-\u0965\u0970\u09F2-\u09F3\u09FA-\u09FB\u09FD\u0A76\u0AF0-\u0AF1\u0B70\u0BF3-\u0BFA\u0C77\u0C7F'
      '\u0C84\u0D4F\u0D79\u0DF4\u0E3F\u0E4F\u0E5A-\u0E5B\u0F01-\u0F17\u0F1A-\u0F1F\u0F34\u0F36\u0F38\u0F3A-\u0F3D'
      '\u0F85\u0FBE-\u0FC5\u0FC7-\u0FDA\u104A-\u104F\u109E-\u109F\u10FB\u1360-\u1368\u1390-\u1399\u1400\u166D-\u166E'
      '\u1680\u169B-\u169C\u16EB-\u16ED\u1735-\u1736\u17D4-\u17D6\u17D8-\u17DB\u1800-\u180A\u180E\u1940-\u1945\u19DE-\u19FF'
      '\u1A1E-\u1A1F\u1AA0-\u1AA6\u1AA8-\u1AAD\u1B5A-\u1B6A\u1B74-\u1B7E\u1BFC-\u1BFF\u1C3B-\u1C3F\u1C7E-\u1C7F\u1CC0-\u1CC7'
      '\u1CD3\u1FBD\u1FBF-\u1FC1\u1FCD-\u1FCF\u1FDD-\u1FDF\u1FED-\u1FEF\u1FFD-\u200B\u200E-\u206F\u207A-\u207E\u208A-\u208E'
      '\u20A0-\u20C0\u2100-\u2101\u2103-\u2106\u2108-\u2109\u2114\u2116-\u2118\u211E-\u2123\u2125\u2127\u2129\u212E'
      '\u213A-\u213B\u2140-\u2144\u214A-\u214D\u214F\u218A-\u244A\u249C-\u24E9\u2500-\u2775\u2794-\u2BFF\u2CE5-\u2CEA'
      '\u2CF9-\u2CFC\u2CFE-\u2CFF\u2D70\u2E00-\u2E2E\u2E30-\u3004\u3008-\u3020\u3030\u3036-\u3037\u303D-\u303F\u309B-\u309C'
      '\u30A0\u30FB\u3190-\u3191\u3196-\u319F\u31C0-\u31E3\u3200-\u321E\u322A-\u3247\u3250\u3260-\u327F\u328A-\u32B0'
      '\u32C0-\u33FF\u4DC0-\u4DFF\uA490-\uA4C6\uA4FE-\uA4FF\uA60D-\uA60F\uA673\uA67E\uA6F2-\uA716\uA720-\uA721\uA789-\uA78A'
      '\uA828-\uA82B\uA836-\uA839\uA874-\uA877\uA8CE-\uA8CF\uA8F8-\uA8FA\uA8FC\uA92E-\uA92F\uA95F\uA9C1-\uA9CD\uA9DE-\uA9DF'
      '\uAA5C-\uAA5F\uAA77-\uAA79\uAADE-\uAADF\uAAF0-\uAAF1\uAB5B\uAB6A-\uAB6B\uABEB\uFB29\uFBB2-\uFBC2\uFD3E-\uFD4F'
      '\uFDCF\uFDFC-\uFDFF\uFE10-\uFE19\uFE30-\uFE6B\uFEFF-\uFF0F\uFF1A-\uFF20\uFF3B-\uFF40\uFF5B-\uFF65\uFFE0-\uFFFD'
      '\U00010100-\U00010102\U00010137-\U0001013F\U00010179-\U00010189\U0001018C-\U000101FC\U0001039F\U000103D0\U0001056F'
      '\U00010857\U00010877-\U00010878\U0001091F\U0001093F\U00010A50-\U00010A58\U00010A7F\U00010AC8\U00010AF0-\U00010AF6'
      '\U00010B39-\U00010B3F\U00010B99-\U00010B9C\U00010EAD\U00010F55-\U00010F59\U00010F86-\U00010F89\U00011047-\U0001104D'
      '\U000110BB-\U000110C1\U000110CD\U00011140-\U00011143\U00011174-\U00011175\U000111C5-\U000111C8\U000111CD\U000111DB'
      '\U000111DD-\U000111DF\U00011238-\U0001123D\U000112A9\U0001144B-\U0001144F\U0001145A-\U0001145D\U000114C6\U000115C1-\U000115D7'
      '\U00011641-\U00011643\U00011660-\U0001166C\U000116B9\U0001173C-\U0001173F\U0001183B\U00011944-\U00011946\U000119E2'
      '\U00011A3F-\U00011A46\U00011A9A-\U00011A9C\U00011A9E-\U00011AA2\U00011B00-\U00011B09\U00011C41-\U00011C45\U00011C70-\U00011C71'
      '\U00011EF7-\U00011EF8\U00011F43-\U00011F4F\U00011FD5-\U00011FFF\U00012470-\U00012474\U00012FF1-\U00012FF2\U00013430-\U0001343F'
      '\U00016A6E-\U00016A6F\U00016AF5\U00016B37-\U00016B3F\U00016B44-\U00016B45\U00016E97-\U00016E9A\U00016FE2\U0001BC9C'
      '\U0001BC9F-\U0001BCA3\U0001CF50-\U0001D164\U0001D16A-\U0001D16C\U0001D173-\U0001D17A\U0001D183-\U0001D184\U0001D18C-\U0001D1A9'
      '\U0001D1AE-\U0001D241\U0001D245\U0001D300-\U0001D356\U0001D6C1\U0001D6DB\U0001D6FB\U0001D715\U0001D735\U0001D74F'
      '\U0001D76F\U0001D789\U0001D7A9\U0001D7C3\U0001D800-\U0001D9FF\U0001DA37-\U0001DA3A\U0001DA6D-\U0001DA74\U0001DA76-\U0001DA83'
      '\U0001DA85-\U0001DA8B\U0001E14F\U0001E2FF\U0001E95E-\U0001E95F\U0001ECAC\U0001ECB0\U0001ED2E\U0001EEF0-\U0001F0F5'
      '\U0001F10D-\U0001FBCA\U000E0001-\U000E007F\U000F0000-\U0010FFFD\uE000-\uF8FF])'
-- </signs>
    );
    IF label = '' THEN
      RETURN 'a dot has nothing on one side';
    ELSIF wrong IS NOT NULL THEN
      RETURN format('"%s" is not allowed in a name', wrong);
    ELSIF label ~ '^-|-$' THEN
      RETURN format('"%s" begins or ends with a hyphen', label);
    ELSIF label LIKE 'xn--%' AND @extschema@.domain__decode(substr(label, 5)) IS NULL THEN
      RETURN format('"%s" does not stand for any letters', label);
    ELSIF octet_length(@extschema@.domain_ascii(label)) > 63 THEN
      RETURN format('"%s" is longer than 63 letters in DNS', label);
    END IF;
  END LOOP;
  IF label ~ '^[0-9]+$' THEN
    RETURN 'it ends with a number';
  ELSIF octet_length(@extschema@.domain_ascii(name)) > 253 THEN
    RETURN 'it is longer than 253 letters in DNS';
  END IF;
  RETURN NULL;
END
$$;

CREATE FUNCTION domain_from(text) RETURNS text
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
AS $$
DECLARE
  blank constant text := U&' \0009\000A\000B\000C\000D\0085\00A0\1680\2000\2001\2002\2003\2004\2005\2006\2007\2008\2009\200A\2028\2029\202F\205F\3000';
  name text := btrim(regexp_replace($1, '[\u200B\u200E\u200F\u202A-\u202E\u2060\u2066-\u2069\uFEFF]+', '', 'g'), blank);
BEGIN
  -- https: and mailto:, but not the port of example.com:8080
  IF name !~ '^[^/:]+:[0-9]+(/|$)' THEN
    name := regexp_replace(name, '^[A-Za-z][A-Za-z0-9+.-]*:(//)?', '');
  END IF;
  name := regexp_replace(name, '[/?#\\\u0009-\u000D\u0020\u0085\u00A0\u1680\u2000-\u200A\u2028\u2029\u202F\u205F\u3000].*$', '');
  name := regexp_replace(regexp_replace(name, '^.*@', ''), ':[0-9]*$', '');
  name := btrim(@extschema@.domain__fold(name), '.');
  IF name ~ '^www\..*\.' THEN
    name := substr(name, 5);
  END IF;
  RETURN CASE WHEN @extschema@.domain_problem(name) IS NULL THEN name END;
END
$$;

-- The endings of the 22 Arab countries, in Latin and in Arabic letters
CREATE FUNCTION domain_arab_endings()
RETURNS TABLE (ending text, ascii text, country text, name text, arabic_name text)
LANGUAGE sql IMMUTABLE PARALLEL SAFE ROWS 37
AS $$
  VALUES
-- <endings>
    ('dz', 'dz', 'DZ', 'Algeria', 'الجزائر'),
    ('الجزائر', 'xn--lgbbat1ad8j', 'DZ', 'Algeria', 'الجزائر'),
    ('bh', 'bh', 'BH', 'Bahrain', 'البحرين'),
    ('البحرين', 'xn--mgbcpq6gpa1a', 'BH', 'Bahrain', 'البحرين'),
    ('km', 'km', 'KM', 'Comoros', 'جزر القمر'),
    ('dj', 'dj', 'DJ', 'Djibouti', 'جيبوتي'),
    ('eg', 'eg', 'EG', 'Egypt', 'مصر'),
    ('مصر', 'xn--wgbh1c', 'EG', 'Egypt', 'مصر'),
    ('iq', 'iq', 'IQ', 'Iraq', 'العراق'),
    ('عراق', 'xn--mgbtx2b', 'IQ', 'Iraq', 'العراق'),
    ('jo', 'jo', 'JO', 'Jordan', 'الأردن'),
    ('الاردن', 'xn--mgbayh7gpa', 'JO', 'Jordan', 'الأردن'),
    ('kw', 'kw', 'KW', 'Kuwait', 'الكويت'),
    ('lb', 'lb', 'LB', 'Lebanon', 'لبنان'),
    ('ly', 'ly', 'LY', 'Libya', 'ليبيا'),
    ('mr', 'mr', 'MR', 'Mauritania', 'موريتانيا'),
    ('موريتانيا', 'xn--mgbah1a3hjkrd', 'MR', 'Mauritania', 'موريتانيا'),
    ('ma', 'ma', 'MA', 'Morocco', 'المغرب'),
    ('المغرب', 'xn--mgbc0a9azcg', 'MA', 'Morocco', 'المغرب'),
    ('om', 'om', 'OM', 'Oman', 'عُمان'),
    ('عمان', 'xn--mgb9awbf', 'OM', 'Oman', 'عُمان'),
    ('ps', 'ps', 'PS', 'Palestine', 'فلسطين'),
    ('فلسطين', 'xn--ygbi2ammx', 'PS', 'Palestine', 'فلسطين'),
    ('qa', 'qa', 'QA', 'Qatar', 'قطر'),
    ('قطر', 'xn--wgbl6a', 'QA', 'Qatar', 'قطر'),
    ('sa', 'sa', 'SA', 'Saudi Arabia', 'السعودية'),
    ('السعودية', 'xn--mgberp4a5d4ar', 'SA', 'Saudi Arabia', 'السعودية'),
    ('so', 'so', 'SO', 'Somalia', 'الصومال'),
    ('sd', 'sd', 'SD', 'Sudan', 'السودان'),
    ('سودان', 'xn--mgbpl2fh', 'SD', 'Sudan', 'السودان'),
    ('sy', 'sy', 'SY', 'Syria', 'سوريا'),
    ('سورية', 'xn--ogbpf8fl', 'SY', 'Syria', 'سوريا'),
    ('tn', 'tn', 'TN', 'Tunisia', 'تونس'),
    ('تونس', 'xn--pgbs0dh', 'TN', 'Tunisia', 'تونس'),
    ('ae', 'ae', 'AE', 'United Arab Emirates', 'الإمارات'),
    ('امارات', 'xn--mgbaam7a8h', 'AE', 'United Arab Emirates', 'الإمارات'),
    ('ye', 'ye', 'YE', 'Yemen', 'اليمن')
-- </endings>
$$;

CREATE FUNCTION domain_arab_country(text) RETURNS text
LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE
AS $$
  SELECT e.country FROM @extschema@.domain_arab_endings() AS e
  WHERE e.ascii = substring(@extschema@.domain_ascii(btrim($1, '. ')) FROM '\.([^.]+)$')
$$;

COMMENT ON FUNCTION domain_from(text) IS 'The domain in an address, a link or an email address, or NULL';
COMMENT ON FUNCTION domain_ascii(text) IS 'The name as DNS keeps it: xn--mgbh0fb.com';
COMMENT ON FUNCTION domain_unicode(text) IS 'The name in its own letters: مثال.com';
COMMENT ON FUNCTION domain_problem(text) IS 'What is wrong with a domain name, or NULL when nothing is';
COMMENT ON FUNCTION domain_arab_endings() IS 'The domain endings of the 22 Arab countries';
COMMENT ON FUNCTION domain_arab_country(text) IS 'The Arab country whose ending the name has, as SA, or NULL';
