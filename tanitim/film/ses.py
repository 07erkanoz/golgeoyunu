import subprocess,sys
A=sys.argv[1]; S=76.0; g=[];f=[]
def ekle(yol,bas,db=0,ss=0,sure=None,giris=0,cikis=0,ek=''):
    i=len(g); a=[]
    if ss: a+=['-ss',str(ss)]
    if sure: a+=['-t',str(sure)]
    g.append(a+['-i',f'{A}/{yol}'])
    z=f'[{i}:a]aresample=48000,aformat=channel_layouts=stereo,volume={db}dB'
    if giris: z+=f',afade=t=in:d={giris}'
    if cikis: z+=f',afade=t=out:st={sure-cikis}:d={cikis}'
    if ek: z+=','+ek
    return i,z+f',adelay={int(bas*1000)}:all=1[a{i}]'
muz,ses,efk=[],[],[]
def m(*a,**k): i,z=ekle(*a,**k);f.append(z);muz.append(i)
def v(*a,**k): i,z=ekle(*a,**k);f.append(z);ses.append(i)
def e(*a,**k): i,z=ekle(*a,**k);f.append(z);efk.append(i)
# muzik: acilista ney, sonra oyunun tema ezgisi; ezginin kendi bitisi filmin sonuna denk gelir
m('audio/perde_ney.ogg',.3,-9,sure=23.5,giris=1,cikis=5)
m('audio/menu_theme.mp3',21.5,-2,ss=166.5,sure=54.5,giris=5,cikis=1.5)
# seslendirme
v('voice/tr/39bc05f1.mp3',3.4,1)
v('voice/tr/a8d9c311.mp3',14.1,2,ss=7.2,sure=2.6,giris=.03,cikis=.1)
v('voice/tr/04e01a99.mp3',16.7,1,sure=4.62,cikis=.1); v('voice/tr/04e01a99.mp3',21.65,1,ss=5.2)
v('voice/tr/1e0488e1.mp3',33.7,1)
# efektler
e('audio/match.wav',.35,-2); e('audio/fire.wav',4.4,-8,giris=0)
for t in(5.9,7.4,8.9): e('audio/fire.wav',t,-9)
for t,d in((5.7,-6),(6.35,-6),(7.65,-5)): e('audio/chain.wav',t,d-4)
e('audio/drum.wav',5.7,-5);e('audio/drum.wav',7.6,-4);e('audio/drum.wav',13.4,-1);e('audio/heartbeat.ogg',13.6,-4,sure=3.0,cikis=.6)
e('audio/fizzle.wav',16.3,-3);e('audio/gust.ogg',17.2,-8);e('audio/splash.wav',24.12,0)
e('audio/amb_cistern.ogg',23.4,-7,sure=18,giris=.6,cikis=1.2)
for t in(25.3,26.6,28.9,34.8,37.5,39.9): e(f'audio/drip_{1 if int(t)%2 else 2}.wav',t,-9)
for n,k in enumerate([9,21,34,46,58,70,82,94,106,118,130,142,154,166,178]): e(f'audio/step_{n%4+1}.wav',33.4+k/24,-13)
e('audio/memory.ogg',28.6,-6);e('audio/pickup.wav',30.2,-10);e('audio/pickup.wav',31.0,-9);e('audio/pickup.wav',31.8,-9)
for i,t in enumerate((41.4,43.6,45.8,48,50.2,52.4,54.6)): e('audio/drum.wav',t,-1 if i%2==0 else -3)
e('audio/glide.wav',41.6,-5);e('audio/gust.ogg',41.4,-9);e('audio/amb_sea.ogg',50.2,-5,sure=2.3,giris=.1,cikis=.3);e('audio/splash.wav',50.25,-10);e('audio/amb_wind.ogg',48,-6,sure=2.3,giris=.1,cikis=.3);e('audio/amb_konya.ogg',52.4,-6,sure=2.2,giris=.1,cikis=.3)
e('audio/amb_cistern.ogg',56.8,-9,sure=12.4,giris=.3,cikis=2);e('audio/suspect.wav',57.8,-5);e('audio/sting.ogg',58.6,-9);e('audio/heartbeat.ogg',57.4,-5,sure=3.2,cikis=.8)
e('audio/firefly.wav',60.4,-3);e('audio/solve.wav',61.2,-6);e('audio/firefly.wav',62.4,-7);e('audio/drum.wav',64,-1);e('audio/memory.ogg',64.2,-5)
e('audio/firefly.wav',70.4,-6);e('audio/bell.wav',72.8,-9)
def grup(l,ad): return ''.join(f'[a{i}]' for i in l)+f'amix=inputs={len(l)}:normalize=0:duration=longest[{ad}]'
f+= [grup(muz,'m0'),grup(ses,'v0'),grup(efk,'e0'),f'[v0]apad=whole_dur={S},asplit[v1][vk]',f'[m0][vk]sidechaincompress=threshold=0.03:ratio=5:attack=60:release=700[m1]','[e0]volume=-2dB[e1]',f'[m1][v1][e1]amix=inputs=3:normalize=0,alimiter=limit=0.89,loudnorm=I=-15:TP=-1.2:LRA=12,afade=t=out:st={S-1.2}:d=1.2,atrim=0:{S}[o]']
c=['ffmpeg','-y','-v','error']+[x for a in g for x in a]+['-filter_complex',';'.join(f),'-map','[o]','-ar','48000','ses.wav']
subprocess.run(c,check=True)
