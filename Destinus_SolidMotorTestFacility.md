---
documentclass: ltjsarticle
header-includes:
  - \usepackage[margin=1in]{geometry} 
  - \usepackage[version=3]{mhchem}
  - \setkeys{Gin}{width=8cm}

title: |
  Destinus Project: Test Facility for Solid Motor
author: |
  Masaya MUROHARA
titlepage: true
titlepage-color: "FFFFFF"

bibliography: refs_Destinus.bib

numberSections: true
autoEqnLabels: true


figureTitle: "Fig. "
tableTitle: "Table "
listingTitle: "Code "
figPrefix: "Fig."
eqnPrefix: "Eq."
tblPrefix: "Table "
lstPrefix: "Code "
---
- [プロジェクト概要](#プロジェクト概要)
  - [参考文献](#参考文献)
- [プルーム中汚染物質とその除去](#プルーム中汚染物質とその除去)
  - [HClの除去](#hclの除去)
    - [HCl除去に必要な水量の概算](#hcl除去に必要な水量の概算)
  - [Al2O3の除去](#al2o3の除去)
- [システム設計](#システム設計)
  - [ダクト断面積](#ダクト断面積)
- [注水によるノイズの低減](#注水によるノイズの低減)
  - [注水の設計](#注水の設計)
- [CFD](#cfd)
- [追加対策](#追加対策)
- [メモ](#メモ)
- [Destinusへの質問](#destinusへの質問)
- [APPENDIX A: SO2の吸収](#appendix-a-so2の吸収)
- [APPENDIX B: SO2とHClの違い](#appendix-b-so2とhclの違い)


# プロジェクト概要
本プロジェクトはDestinus社の固体ロケットモータの地上燃焼試験設備の環境適合性および運用安全性を確認することを主目的とする．確認方法として文献調査，0次元モデル解析，および2D/3D CFD解析が想定される．具体的な検討課題として以下が挙げられる．

1. 水噴射による汚染物質排出量の最小化
2. スクラバによる推力測定への影響
3. バンカー内圧力の時間変化
4. プルームによるバンカー構造物への熱負荷

その他，スクラバの概略システム設計，スケーリング則，追加対策の提案などがある．

## 参考文献
本プロジェクトでは実験的・経験的関係式とCFDによる数値計算の両者が重要になる．前者については主に[@Barbarika1978-pn]を参照する．本文献では小型（22 kN），中型（220 kN），大型（2000 kN）の3つのスケールについて考慮されている．Destinusのターゲット推力範囲は5-120 kN級であり，本文献で十分にカバーされている．また，将来的な大型化にも対応可能である．また，小型スケールを用いて実際に10秒間の燃焼試験を行っている．

音響に関する論文として以下を読みたいが，入手できない
* https://arc.aiaa.org/doi/10.2514/1.43421


# プルーム中汚染物質とその除去
固体ロケットモータ(SRM)の構成によるが，一般的にプルーム中の汚染物質としてAl2O3とHClがほとんどを占める．このうち，HCl除去が特に重要であり，Al2O3は副次的に除去可能とされている．

## HClの除去
### HCl除去に必要な水量の概算
HClは非常に高い水溶性を持つため，純水によってHClを吸収することができる．ただし単なる吸収では蒸発の際に放出される可能性があるため，アルカリ性水溶液を噴射することが有効と考えられる．本プロジェクトでは純水を用いて計算を行い，アルカリ性水溶液の利用については追加対策として整理する．さて，HCl吸収のためにはプルーム中に液相の水が存在する必要があり，すなわちプルーム温度が100度以下に下がっている必要がある．そのため，イジェクタを多段とし，1段目はプルーム冷却用，2段目以降がHCl吸収用とするのが合理的である．この構成では1段目をクエンチング部，2段目以降をスクラブ部と考える．[@fig:Rw_parameters]に示すように，ロケット出口における質量流量を $\dot{m}_{\mathrm{e}}$ ， $i$ 段目の注水量を $\dot{m}_{\mathrm{w}, i}$ として注水率を $R_{\mathrm{w},i} = \dot{m}_{\mathrm{w}, i} / \dot{m}_{\mathrm{e}}$ と定義すれば $R_{\mathrm{w},1} > 5.6$ でプルーム温度は100度以下になっており，十分に冷却できている．[@Barbarika1978-pn] したがって，1段目での水噴射量は $R_{\mathrm{w},1} = 5.6$ とする．ただし，この冷却においてはプルームにより引き込まれた空気に含まれる酸素が完全に燃焼することが想定されており，保守的な見積もりになっていることに注意する．

![Ejected water ratio vs. plume density, temperature, and velocity](img_Destinus/Rw_parameters.png){#fig:Rw_parameters}

クエンチング部出口，すなわちスクラブ入口では蒸発した水蒸気の影響でノズル出口と比べてかなりHCl分圧が低下している．スクラブ入口での液相，気相それぞれのHClモル濃度を $x$ ， $y$ とし，添え字にinとoutを用いることとする．入口での気相HCl濃度 $y_{\mathrm{in}}$ のうち除去率を $\eta$ とすれば出口での気相HCl濃度は $y_{\mathrm{out}} = \eta y_{\mathrm{in}}$ である．このとき，HClの気液平衡曲線から出口での液相HCl濃度 $x_{\mathrm{out}} も求められる．この入口・出口でのx,yを結んだ直線の傾きが最小の気相-液相比になる．これを図に整理すれば[@fig:HCL_removal_barbarika]となる．仮にスクラバ入口でx = 0.0，y = 0.024，スクラバ出口でy = 9.6E-5を仮定すればx = 0.006であり，直線の傾きは3.62となる．以上からスクラバ出口での液相HCl濃度が分かり，必要水量が概算される．Barbarikaらの概算ではスクラブ部ではinletの99.6 \% のHClを除去する仮定で $R_{\mathrm{w},>2} = 8.8$ とされている．

![Mole fraction of HCl in liquid and gas phase. The dotted line is an equilibrium curve of HCl at T = 100 degC and P = 0.9 atm.](img_Destinus/HCL_removal_barbarika.png){#fig:HCL_removal_barbarika}


さて，ここからはHClの液滴への吸収を考える．気相のHClの液滴水への吸収は境膜モデルで考えることができる．すなわち，HClのモル流量 $N$ は総括移動係数 $k_{\mathrm{g}}$ ，プルーム中のHCl分圧を $p_{\mathrm{g}}$ ，HClの飽和分圧を $p_{\mathrm{e}}$ とすれば

$$
N = k_{\mathrm{g}} \left( p_{\mathrm{g}} - p_{\mathrm{e}}\right)
$${#fig:molar_flux}

である．前述の通りHClの水への溶解度は非常に高いため，液相側の物質移動抵抗は無視でき，気相側の境膜抵抗が総括抵抗として扱われる．境膜モデルで考えられる物質移動を仮に物理移動と呼ぶ．物理移動によって水に吸収されたHClは電離し，液相内HCl濃度は低下する．これにより液滴は多量のHClを吸収することができる．ただし，電離までCFDでのモデル化を行うと計算コストが増加してしまうため，本プロジェクトでは物理移動のみを対象とする．これは安全側の見積もりになる．
気相流の中に球状粒子が存在し，この粒子に対して気相が溶解することを考える．このような状況での気相の液滴への移動係数はSh数によって表される．Sh数については層流域（ $1 < Re < 500$ ）に対してはFrösslingの式，層流＋乱流域（ $1 < Re < 48000$ ）に対してはGeankoplisの式を用いる．[@Barbarika1978-pn]（1978年発行）ではFrösslingの式を用いているが，これは1972年に報告されたGeankoplisの式の実績が少なかったからと思われる．本プロジェクトではGeankoplisの式を用いる．すなわち，

$$
Sh = 2 + 0.552 Re^{0.53}Sc^{1/3}
$${#eq:Geankoplis_eq}

である．ここでSh，Re，Scはそれぞれシアウッド数，レイノルズ数，シュミット数の無次元数であり，それぞれ以下で定義される．

$$
Sh = \frac{k_{\mathrm{g}} d_{\mathrm{w}}}{D_{\mathrm{g}}}
$${#eq:Sh}

$$
Re = \frac{d_{\mathrm{w}} u_{\mathrm{G}} \rho_{\mathrm{G}}}{\mu_{\mathrm{G}}}
$${eq:Re}

$$
Sc = \frac{\mu_{\mathrm{G}}}{\rho_{\mathrm{G}} D_{\mathrm{g}}}
$$

である．ここで $k_{\mathrm{g}}$ は気相側物質移動係数， $d_{\mathrm{w}}$ は液滴径， $D_{\mathrm{g}}$ は気相拡散係数である．液滴径はNakiyama-Tanasawaの式により

$$
d_{\mathrm{w}} \; \mathrm{[cm]} = \frac{1}{2u_{\mathrm{G}}} + 91.8 \left( \frac{Q_{\mathrm{L}}}{Q_{\mathrm{G}}} \right)^{1.5}
$${#eq:nakiyama-tanasawa}

である．ここで $u$ は流速 $\mathrm{[m/s]}$ ， $Q$ は体積流量 $\mathrm{[m^3/s]}$ である．また，添え字 $L$ ， $G$ はそれぞれバルク液体，バルク気体を表す．これらのうち，問題になるのはHClのプルーム内での拡散係数 $D_{\mathrm{g}}$ である．このような混合気体の輸送特性はCanteraというオープンソフトウェアによって計算が可能である．
最後にHClの液滴中での飽和分圧を求める．このために必要なヘンリー定数はいまだに信頼性の高い値はなく，また参照可能な値としてT = 273-303 Kのものしかない[@Sander2023-ki] [@UnknownUnknown-aq]．本プロジェクトではヘンリー定数として $H = 19 \; [\mathrm{mol/kg/bar}]$ を定数として用いる．定性的には温度が上がるほどにヘンリー定数は下がるため，これは溶解するHCl量を過大評価してしまうことに注意が必要である．

## Al2O3の除去
Al2O3は融点が2345K，沸点が3250Kである．一般にSRMノズル出口における火炎温度は2500 K前後であるためノズル出口では液相で存在し，その後プルーム温度の低下に従って凝縮し固相となる．プルーム内でのAl2O3粒子の粒形は初期粒径や流れ場に依存するが，一般に10-100um程度のオーダー感のようである．
1967年，Radkeらにより実験的・経験的にモータ下流での粒子径がノズル径をパラメータとして与えられた．[@Barbarika1978-pn]

$$
\begin{aligned}
d_{\mathrm{p}} &= A + BD_{\mathrm{t}} + CD_{\mathrm{t}}^2 + DD_{\mathrm{t}}^3 + ED_{\mathrm{t}}^4 + FD_{\mathrm{t}}^5  \\
  A &= 1.439\\
  B &= 6.2403 \times 10^{-1}\\
  C &= -3.0535 \times 10^{-3}\\
  D &= -4.278 \times 10^{-4}\\
  E &= 8.6194 \times 10^{-6}\\
  F &= -4.634 \times 10^{-8}\\
\end{aligned}
$${#eq:dp_plume}

ここで $d_{\mathrm{p}}$ は粒子質量平均径 $[\mathrm{\mu m}]$ であり， $D_{\mathrm{t}}$ はノズルスロート径 $[\mathrm{inch}]$ である．この単位によく注意する．また，適用範囲は $0.24 \; [\mathrm{m}] < D_{\mathrm{t}}<2.26 \; [\mathrm{m}]$ である．両者の関係を[@fig:alumina_diameter]に示す．

![Nozzle throat diameter vs. Alumina mean mass diameter.](img_Destinus/alumina_diameter.png){#fig:alumina_diameter}

その後の研究で，粒径はbimoal分布であり，1-20 umの範囲に加えてサブミクロンの範囲に別のピークがくるというものもあるが，おおむね10-100 um程度ということで決着しているようである．Al2O3の捕集は主にHClの除去の副次的な効果として現れる．すなわち，適切なHCl除去によりAl2O3も同時に質量基準で99%以上が除去されるようである．これはプルーム中の水液滴にアルミナ粒子が衝突し，水に捕集されること，および酸性ミスト除去のための下流フィルタによるものである．



# システム設計
## ダクト断面積
クエンチング部において，水が十分に蒸発して飽和蒸気となり，かつプルーム流速が100 m/s程度まで減速することが重要である．これにより十分な冷却と，その後のスクラブ部でのHCl除去に十分な滞留時間を確保することができる．コンポジット材でのSRMを念頭におけば，ダクト断面積 $A_{\mathrm{duct}}$ は

$$
A_{\mathrm{duct}} = \frac{F [\mathrm{N}]}{40,000 [\mathrm{N/m^2}]}
$${#eq:duct_area}

として与えられる．[@Barbarika1978-pn]Destinusの想定する5-120 kNの推力帯においては[@fig:duct_size]に示すような関係となる．ただし，ダクトサイズは断面積が円形の場合と正方形の場合とを示している．

![thrust vs. duct_size.](img_Destinus/duct_size.png){#fig:duct_size}

# 注水によるノイズの低減
超音速ジェットにおけるノイズは主に

* ジェットと周辺大気との混合・せん断による音響振動
* 過膨張・不足膨張による衝撃波（ショックセル）による振動
* プルーム中の未燃燃料のafter burningによる低周波ノイズ

として考えられる．当然ながらこれは自由空間におけるプルーム由来の音響に限った話であり，バンカー内での音響反射・減衰などは考えられていない．あるロケットが推力 $F$ ，ノズル出口速度 $u_{\mathrm{e}}$ のプルームを放出するとき，音響効率を $\eta$ とすれば全体音響パワー $W_{\mathrm{a}}$ は

$$
W_{\mathrm{a}} = \eta F u_{\mathrm{e}}
$${#eq:acoustic_power}

であり，デシベルの単位に直せば

$$
L_{\mathrm{w}} = 10 \log_{10}W_{\mathrm{a}} + 120, \; \mathrm{(re 10^{-12} watts)}
$${#eq:acoustic_power_level}

である．この時，一般に $\eta$ は0.005から0.01程度の値を取ることが知られており，主に0.005が使用されるようである．このスケール則は固体・液体ロケットの区別なく使用可能である．冷却水の噴射は急冷によりプルームの超音速領域を短くし，ショックセルを減少させることなどにより音響パワーを減衰させることが可能である．[@Eldred1971-rk]によれば $R_{\mathrm{w}} = 2$ 程度の注水によって音響パワーを10dB程度低減させた例が報告されている．ここで音響パワーレベルを $L_{\mathrm{w}}$ とし，低減策前後の音響パワーをそれぞれ $W_1$, $W_2$ とすれば

$$
\Delta L_{\mathrm{w}} = 10 \log_{10}\left( \frac{W_1}{W_2} \right)
$$

である．10dBの低減，すなわち $\Delta L_{\mathrm{w}} = 10$ は $W_2 = 1/10 W_1$ を示しており，音響パワーの90%が低減されたことを意味する．

冷却水の噴射はクエンチング部やデフレクタ上部など複数個所で行うことで消音効果を高めることができる．ただし，音響抑制の詳細な物理は分かっておらず，注水によるノイズ低減の定量評価は難しい[@Keegan2001-pu]．経験的には抑制効果は最大で20dB程度とされる[@Keegan2001-pu]．スペースシャトルに関する研究では，水噴射によって $R_{\mathrm{w}} = 10$ で $\Delta L_{\mathrm{w}} \approx 14$ 程度の音響低減に成功している．

![Water injection ratio vs. Reduction overall sound pressure level. It should be noted that the tested engines were 6.4%-scale SSME+SRM.](img_Destinus/Reduction_sound_SST.png){#fig:acoustic_reduction_level}

## 注水の設計

* 注水角度はプルーム軸に対して45-60度程度が良いとされる．90度の場合，水のプルームへの貫入がより早く，冷却効果も高まるが，同時に低周波数帯のノイズを増加させる[@Zolla2022-ol]．
* ショックセルを減らす観点ではノズル出口に近いほど良い．この意味でノイズサプレッサとしての注水とクエンチングとしての注水は兼ねることができると思われる．ただし近すぎる場合のイジェクタの熱焼損などのリスクは考慮されていない．
* 注水量は $R_{\mathrm{w}} \sim 3-5$ がよい．注水量が多いほどにノイズ低減効果が増すが，ある一定量を超えるとその効果は限定的になるためである[@Zolla2022-ol]．この報告は[@fig:acoustic_reduction_level]と多少矛盾する．なぜなら[@fig:acoustic_reduction_level]では $R_{\mathrm{w}} \approx 10$ 程度までノイズ低減効果を確認できるためである．この違いについてはコストや地上設備構成，スケールなどいくつかの要因が考えられる（例えば小型ロケットでもともとの音響パワーレベルが小さかった場合，ノイズ低減の努力は少なくできる）．本プロジェクトにおいてはクエンチング部ですでに $R_{\mathrm{w}} = 5.6$ を予定しているため，合理的な値に収まっていると言える．
* 噴射される水が微粒化されているほどに抑制効果が向上する．微粒化の方法として噴射圧力をあげることがあるが，10 bar以上程度になると寄生ノイズが発生するとも述べられている．2-10 bar程度に収めるのが良く，この例では8 barとされている．
* オリフィス設計：フラットファンノズルを採用し，出口はV字カットにより楕円形上とする．噴射広がり角は水カバー範囲がノズル出口径の75%程度となるように設計する．また，イジェクタ流路入り口部にラウンド（流路径の1.5倍）をつけ，流路長さを流路径の6倍程度にすることで噴射量の再現性やキャビテーションの抑制が可能である．
* マニフォールド設計：マニホールド内部流速を1m/sにすることで圧力損失の抑制，各イジェクタへの給水量・圧力の均一分配を可能にあする．

# CFD
本プロジェクトにおいては凍結流を仮定する．この場合，プルーム内での化学反応は無視されるためにafter bunrningを無視することとなる．水噴射によりプルーム冷却が行われていればafter burningは大幅に抑制されることが分かっているが，

# 追加対策

* 遠心分離機またはデミスターの採用
* 注入する水をアルカリ性にする．
* デフレクタ上部からも水を噴射する


# メモ

Water injectorは主に二つの目的で使用される．１）プルーム温度を下げ，実験設備への熱負荷を下げる，２）化学物質を回収する．特に２）については噴射する水にカルシウムを混ぜるなどの方法が取られることもある．

スクラバとしては水平方向にプルーム噴射→ディフレクタ→垂直タワー＋水噴射がよいらしい．確かに過去のNASA資料などでもこの形状を見た覚えがある．一方で最近の試験場では水平プルームにすぐに水噴射している構成もよく見る気がする．これはやっぱ製造が簡単だからというのはありそう．

意外とAl2O3とHCLとかpollutantを包括的に扱うのは珍しい？

* 1957年製造のNASA Glenn Research Centerの設備については建設の歴史や機能についてで設計などの技術文書としては存在しない．
* LOX/LH2の研究では排出物のメインがH2O/CO2あたりなのでpollutantという文脈では語られない．それよりも高温プルームによる熱負荷の文脈がメイン（LOX/LH2プルームの温度は> 3000K，SRMプルームでは2500K程度）．
* メインのpollutantはHCLとAl2O3．Al2O3は99%以上が回収された事例あり．要調査．HCLについてはKOHの噴射で対応しているらしい．ただ，どうも読んでいるとKOHは別にどうでもよくて，純水でよさそう．回収後に処理すればいいという感じらしい．いや違うかも？吸収という観点だけで言えば純水でいいんだけど，アルカリ性水を使用することで水が仮に蒸発しちゃっても酸性ガスが再放出されないというのが重要そう．
* NUMERICAL SIMULATION OF WATER COOLING OF THE PLUME OF AN EXPERIMENTAL SOLID ROCKET MOTORがよさそうだけど，ダウンロードできない．
* デミスターの配置はfurther mitigation strategyとして採用可能そう．
* メインで読んでいるSacconeらの論文はmass flow rateが0.2-1 kg/s程度であり，今回Destinusの目標は2-53 kg/sなのでかなり幅があることに注意．
* 水の質量流量じゃなくて噴射流速自体が重要な場合，mdot_SRMに対してかなり水流量を絞ったりしないといけないのでこれが問題になりそう．絞り流路にできるかな？
* 


# Destinusへの質問
* 酸性ミストの生成を防ぐため，水にカルシウムを混ぜるとの記述を見つけた．現状想定しているのはこのようなアルカリ性の水か，それとも純水か．

# APPENDIX A: SO2の吸収
HClのような酸性気体の水への吸収について，より多くの研究があるSO2を代表例として平衡状態における吸収を考える．酸性気体の水への吸収には物理吸収と電離の2つの物理現象を考える．それぞれの化学式は

$$
\mathrm{SO_2(g)\rightleftharpoons SO_2(aq)}
$${#eq:SO2_ch_absorption}

$$
\mathrm{SO_2(aq)+H_2O\rightleftharpoons H^+ + HSO_3^-}
$${#eq:SO2_ch_ionization1}

である．ここで[@eq:SO2_ch_absorption]は物理吸収，[@eq:SO2_ch_ionization1]は第一電離を表し，第二電離以降は無視できる程度である．さて，物理吸収はヘンリー則により表される．すなわち，ヘンリー定数 $k_{\mathrm{H}}$ をもちいて

$$
[\mathrm{SO_2}]_{\mathrm{aq}}=k_H \; p_{\mathrm{SO_2}}
$$[#eq:SO2_henry_equ]

である．ここで $[\mathrm{SO_2}]_{\mathrm{aq}}$ は平衡状態の溶液中のSO2モル濃度, $p_{\mathrm{SO_2}}$ は気相側のSO2分圧である．一方，第一電離は平衡時の液相内モル濃度は以下の関係にある．

$$
K_1=
\frac{[\mathrm{HSO_3^-}][\mathrm{H^+}]}
{[\mathrm{SO_2}]_{\mathrm{aq}}}
$${#eq:SO2_ionization1}

ここで $[\mathrm{X}]$ は分子Xのモル濃度であり，単位は一般に $[\mathrm{mol-SO_2/L-solution}]$ である．もちろん適切な単位変換により $[\mathrm{mol-SO_2/kg-solution}]$ とも表される．式[@eq:SO2_ch_ionization1]から平衡状態においては $[\mathrm{H^+}] = [\mathrm{HSO_3^-}]$ であることから式[@eq:SO2_ionization1]は

$$
[\mathrm{HSO_3^-}] = \sqrt{K_1 [\mathrm{SO_2}]_{\mathrm{aq}}}
$${#eq:SO2_ionization1_ver2}

となる．したがって，水に吸収される分子Sの量（ $\mathrm{SO_2}$ ではないことに注意）は

$$
\begin{aligned}
[\mathrm{S}] &= [\mathrm{SO_2}]_{\mathrm{aq}} + [\mathrm{HSO_3^-}] \\
&= k_H \; p_{\mathrm{SO_2}} + \sqrt{K_1 k_H \; p_{\mathrm{SO_2}}}
\end{aligned}
$${#eq:absorbed_S}

となる．ここでヘンリー係数 $k_{\mathrm{H}}$ や電離係数 $K_1$ はいくつかのモデルが提案されている．例えばRabeら[@Rabe1963-az]は1963年に以下の式を提案している．

$$
k_{\mathrm{H}} = \exp \left(\frac{2851.1}{T} - 9.3795 \right)
$${#eq:Rabe_Henry_constant}

$$
K_1 = \exp \left(\frac{1972.5}{T} - 10.9670 \right)
$${#eq:Rabe_K1}

また，Amedeoら[@Amoresano2023-vm]は以下の式を使用している．

$$
k_{\mathrm{H}} = \frac{7.1 \times 10^{-4}}{RT} \exp \left(\frac{3145}{T}\right) [\mathrm{mol \; atm / L}]
$${#eq:Amedeo_Henry_constant}

$$
K_1 = 1.9 \times 10^{-5} \exp \left(\frac{2022}{T} \right) [\mathrm{kmol/ m^3}]
$${#eq:Amedeo_K1}

いずれの表式においても二つの係数は液相温度 $T$ の関数となっていることが分かる．ここではAmedeoらの表式を用いるとして，単位をそろえる． $R$ はグローバル気体定数であり， $R = 8310 \; [\mathrm{Pa \; L / K \; mol}] = 0.0820574 \;  [\mathrm{atm \; L / K \; mol}]$ なので

$$
\begin{aligned}
k_{\mathrm{H}}
&= \frac{7.1 \times 10^{-4}}{RT} \exp \left(\frac{3145}{T}\right) \; [\mathrm{mol / atm \; L}] \\
&= \frac{8.65248 \times 10^{-3}}{T} \exp \left(\frac{3145}{T} \right) \; [\mathrm{mol / atm \; L}] \\
&= \frac{8.65248}{T} \exp \left(\frac{3145}{T} \right) \; [\mathrm{mol / atm \; m^3}]
\end{aligned}
$${#eq:Amedeo_Henry_constant_ver2}

および

$$
\begin{aligned}
K_1
&= 1.9 \times 10^{-5} \exp \left(\frac{2022}{T} \right) \; [\mathrm{kmol/ m^3}]\\
&= 1.9 \times 10^{-2} \exp \left(\frac{2022}{T} \right) \; [\mathrm{mol/ m^3}]
\end{aligned}
$${#eq:Amedeo_K1_ver2}

となる．したがって，平衡状態における水に吸収される $S$ の量は式[@eq:absorbed_S]から

$$
\begin{aligned}
[\mathrm{S}]
&= [\mathrm{SO_2}]_{\mathrm{aq}} + [\mathrm{HSO_3^-}] \\
&= k_H \; p_{\mathrm{SO_2}} + \sqrt{K_1 k_H \; p_{\mathrm{SO_2}}}\\
&= \frac{8.5248 p_{\mathrm{SO_2}}}{T}
\exp\left(\frac{3145}{T}\right) 
+\sqrt{
\frac{0.164397 p_{\mathrm{SO_2}}}{T}
\exp\left(\frac{5167}{T}\right)
}
\end{aligned}
$${#eq:absorbed_S2}

となる．ただし単位は $[\mathrm{mol-SO_2/m3-H_2O}]$ である．また，式中で $p_{\mathrm{SO_2}}$の単位は $\mathrm{atm}$ であることに注意する．したがって，平衡状態においてはSの吸収量は気相側SO2分圧および液相温度で決定されることがわかる．

式[@eq:absorbed_S2]での計算結果および実測データ[@1999-jx]との比較をそれぞれ[@fig:calculated_absorbed_SO2]および[@fig:Relative_error]に示す．20度における最低分圧では59 \% と大きなエラーがあるが，それ以外の区間では±10 \% 程度に収まっており，十分に良い精度であると言える．

![Calculated absorbed SO2 mass by water.](img_Destinus/APPENDIX_Calculated_SO2_absorption.png){#fig:calculated_absorbed_SO2}

![Relative error of calculated SO2 mass fraction against measured data.](img_Destinus/APPENDIX_Error_absorbed_SO2.png){#fig:Relative_error}

ここまでに述べたSO2吸収モデルは完全な平衡状態を仮定しており，平衡に達するまでの時間は別途議論が必要である．Saboniら[@Saboni2001-wc]は垂直風洞を用いて，直径5.76 mmの液滴を浮遊させることで長時間の液滴中のSO2の濃度変化を実験的に調べた．これにより，平衡状態の値が実験的に求められている．ただし，本実験の温度は10度程度であり，本プロジェクトで主としている100度程度の温度ではないことに注意する．本モデルと実験結果との比較を[@fig:comparison_with_measurement]に示す．図より，いずれの場合も平衡状態ではよく結果を推定できていることが分かる．実験平均値との相対誤差はそれぞれのケースで16.4%と17.2%であり，本モデルがSO2の吸収量を過大評価する傾向にあることが分かる．

![Comparison of SO2 mole concentration at equilibrium state between measurement data and estimated number.](img_Destinus/APPENDIX_SO2_absorption_comparision_Saboni.png){#fig:comparison_with_measurement}

# APPENDIX B: SO2とHClの違い
SO2はHClに比べて水への溶解度が小さく，理想希薄溶液として扱われる．[@eq:SO2_ionization1]で表される電離定数 $K_{\mathrm{a}}$ （電離の第一，第二などを考えない一般化のために添え字を変えている）は酸解離定数などとも呼ばれ，本来はある化学種 $i$ の活量 $a_i$ により定義される．ただし，SO2のように希薄溶液であればこの活量 $a_i$ はモル濃度により近似される．[@eq:SO2_ionization1]はこの希薄溶液仮定の結果としてモル濃度で表されている．これは溶質（水溶液であればH2O ）の活量が $a_\mathrm{H_2O} \approx 1$ ということである．一方のHClはSO2に比べて溶解度が大きく，希薄溶液仮定が成立しない．そのため，この活量を正しく理解する必要がある．

さて，電離定数 $K_{\mathrm{a}}$ は対数表示により $\mathrm{p} K_{\mathrm{a}}$ が用いられる．$\mathrm{p} K_{\mathrm{a}} < 0$で強酸であり，HClは常温で $\mathrm{p} K_{\mathrm{HCl}} \approx -7$ なので強酸である．ただし，特に強酸の値は求めることが難しく，文献によって値が異なる．また，強酸は水中で水平化されるために電離定数の絶対値そのものの重要性は低い．ちなみにSO2は $\mathrm{p} K_{\mathrm{SO_2}} \approx 1.8$ 程度であり弱酸である．