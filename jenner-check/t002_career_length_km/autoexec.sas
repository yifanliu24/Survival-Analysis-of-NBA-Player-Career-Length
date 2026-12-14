/* cap input rows for the captured run */
options obs=100;

/* sample rows standing in for Players.csv, player_data.csv and Seasons_Stats.csv */
data roster;
  infile datalines dsd;
  length nm $ 24 pos $ 5 ht $ 5 col $ 24 city $ 16 st $ 14;
  input nm $ ys ye pos $ ht $ wt bdate :yymmdd10. col $ city $ st $;
  datalines;
Alexander Hamilton-Smith,2017,2018,G-F,6-6,200,1993-08-01,,Palma de Mallorca,Illes Balears
Tom Archer,1990,1999,F,6-9,225,1966-03-12,Duke University,Chicago,Illinois
Ray Bell,1985,1990,G,6-1,185,1962-07-30,Kansas University,Austin,Texas
Carl Cole,1980,1996,C,7-0,250,1958-01-09,Ohio State,Columbus,Ohio
Dan Drake,1995,1998,F-C,6-10,235,1972-11-21,Purdue University,Gary,Indiana
Eli Evans,2000,2012,G,6-3,195,1978-05-05,Kentucky University,Louisville,Kentucky
Fred Flynn,1975,1979,C-F,6-11,240,1953-09-17,UCLA,Los Angeles,California
Gus Grant,1988,2003,F,6-8,230,1965-02-28,Duke University,Raleigh,North Carolina
Hal Hayes,2005,2008,G,5-11,170,1983-12-03,Gonzaga University,Spokane,Washington
Ian Ives,1992,2001,G-F,6-5,210,1970-04-14,Michigan University,Detroit,Michigan
Jay Jones,1998,2010,F-C,6-9,255,1976-06-22,Texas University,Houston,Texas
Kip Kane,1983,1985,G,6-0,175,1961-10-10,,Chicago,Illinois
Lou Lane,2010,2018,C,6-11,265,1988-08-19,Syracuse University,Syracuse,New York
Max Moss,1979,1991,F,6-7,215,1957-03-03,UNC,Charlotte,North Carolina
;
run;

data player_data;
  length name $ 24 position $ 5 height $ 5 college $ 24;
  set roster;
  name=nm; year_start=ys; year_end=ye; position=pos; height=ht; weight=wt+2;
  birth_date=dhms(bdate,0,0,0); college=col;
  keep name year_start year_end position height weight birth_date college;
run;

data players;
  length var1 8 Player $ 24 collage $ 24 birth_city $ 16 birth_state $ 14;
  set roster(firstobs=1 obs=12);
  var1=_n_-1; Player=nm; if _n_=2 then Player=trim(nm)||'*';
  height=round(((input(scan(ht,1,'-'),f1.)*12+input(scan(ht,2,'-'),f2.))*2.54),1);
  weight=round(wt*0.453592,1); collage=col; born=year(bdate);
  birth_city=city; birth_state=st;
  keep var1 Player height weight collage born birth_city birth_state;
run;

data Seasons_Stats;
  length var1 Year 8 Player $ 24 Pos $ 5 Age 8 Tm $ 3
         G GS MP PER TS_ _3PAr FTr ORB_ DRB_ TRB_ AST_ STL_ BLK_ TOV_ USG_ blanl
         OWS DWS WS WS_48 blank2 OBPM DBPM BPM VORP FG FGA FG_ _3P _3PA _3P_
         _2P _2PA _2P_ eFG_ FT FTA FT_ ORB DRB TRB AST STL BLK TOV PF PTS 8;
  set roster;
  Player=nm; Pos=pos;
  do Year=ys to min(ye,ys+5);
    var1+1;
    Age=Year-year(bdate);
    Tm=scan('CHI LAL BOS NYK',1+mod(Year+length(nm),4),' ');
    G=60+mod(Year*7,23); GS=mod(Year,G); MP=G*(18+mod(Year,17));
    FG=G*3+mod(Year,9); FGA=FG*2; FT=G+mod(Year,13); FTA=FT+5;
    TRB=G*2+mod(Year,5); AST=G+mod(Year*3,17); PF=G+mod(Year,11);
    PTS=2*FG+FT+mod(Year,7);
    output;
  end;
  keep var1 Year Player Pos Age Tm G GS MP PER TS_ _3PAr FTr ORB_ DRB_ TRB_ AST_ STL_ BLK_ TOV_ USG_ blanl
       OWS DWS WS WS_48 blank2 OBPM DBPM BPM VORP FG FGA FG_ _3P _3PA _3P_
       _2P _2PA _2P_ eFG_ FT FTA FT_ ORB DRB TRB AST STL BLK TOV PF PTS;
run;
