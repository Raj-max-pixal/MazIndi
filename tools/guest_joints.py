# where the joints of a posed figure are: seen from the front, depth from the middle between front and back
import sys,json; sys.path.insert(0,__import__('os').path.dirname(__import__('os').path.abspath(__file__)))
from guest_raster import *
import mediapipe as mp
from mediapipe.tasks.python import vision, BaseOptions
D=sys.argv.pop(1).rstrip('/')+'/'; n=sys.argv[1]; z=np.load(D+n+'.npz'); V=z['V'].astype(float); V=(V-[(V[:,0].max()+V[:,0].min())/2,V[:,1].min(),(V[:,2].max()+V[:,2].min())/2]); V*=1.7/V[:,1].max(); yaw=float(sys.argv[2]) if len(sys.argv)>2 else 0; c,s=np.cos(yaw),np.sin(yaw); V=V@np.array([[c,0,s],[0,1,0],[-s,0,c]]).T
im,(k,ctr,hy,size),zf=view(V,z['T'],z['U'],Image.open(D+n+'.png'),0,(640,1024)); Vb=V*[1,1,-1]; _,_,zb=view(Vb,z['T'],z['U'],Image.open(D+n+'.png'),0,(640,1024)); zb=-zb
det=vision.PoseLandmarker.create_from_options(vision.PoseLandmarkerOptions(base_options=BaseOptions(model_asset_path=''+__import__('os').path.dirname(__import__('os').path.dirname(__import__('os').path.abspath(__file__)))+'/vision-ai/models/pose_landmarker_lite.task'),min_pose_detection_confidence=.2)); r=det.detect(mp.Image(image_format=mp.ImageFormat.SRGB,data=im.copy()))
N={11:'shoulder_L',12:'shoulder_R',13:'elbow_L',14:'elbow_R',15:'wrist_L',16:'wrist_R',19:'index_L',20:'index_R',21:'thumb_L',22:'thumb_R',23:'hip_L',24:'hip_R',25:'knee_L',26:'knee_R',27:'ankle_L',28:'ankle_R',29:'heel_L',30:'heel_R',31:'toe_L',32:'toe_R',0:'nose',7:'ear_L',8:'ear_R'}
J={}; out=im.copy(); WL=r.pose_world_landmarks[0]; A,Bq,Cq=(V[z['T'][:,i]] for i in range(3))
def layers(x,y):      # the solid stretches along the line of sight through (x,y)
    d=(Bq[:,0]-A[:,0])*(Cq[:,1]-A[:,1])-(Cq[:,0]-A[:,0])*(Bq[:,1]-A[:,1]); d=np.where(abs(d)<1e-12,1e-12,d); u=((x-A[:,0])*(Cq[:,1]-A[:,1])-(Cq[:,0]-A[:,0])*(y-A[:,1]))/d; v=((Bq[:,0]-A[:,0])*(y-A[:,1])-(x-A[:,0])*(Bq[:,1]-A[:,1]))/d; m=(u>=0)&(v>=0)&(u+v<=1); q=sorted((A[m,2]+u[m]*(Bq[m,2]-A[m,2])+v[m]*(Cq[m,2]-A[m,2])).tolist()); o=[]
    for a in q:
        if o and a-o[-1][1]<.012: o[-1][1]=a
        elif o and len(o[-1])==2 and o[-1][0]==o[-1][1]: o[-1][1]=a
        else: o.append([a,a])
    return [t for t in o if t[1]-t[0]>.015]
for i,nm in N.items():
    p=r.pose_landmarks[0][i]; x,y=int(np.clip(p.x*size[0],0,size[0]-1)),int(np.clip(p.y*size[1],0,size[1]-1)); best=None
    for R in range(0,60):
        yy,xx=np.mgrid[max(0,y-R):min(size[1],y+R+1),max(0,x-R):min(size[0],x+R+1)]; ok=zf[yy,xx]>-1e8
        if ok.any(): d=(yy-y)**2+(xx-x)**2+1e9*~ok; j=np.unravel_index(d.argmin(),d.shape); y2,x2=yy[j],xx[j]; break
    X_,Y_=(x2-size[0]/2)/k+ctr[0],hy-(y2-20)/k; Lz=layers(X_,Y_); zz=float((zf[y2,x2]+zb[y2,x2])/2); other=i+1 if i%2 else i-1
    if len(Lz)>=2 and i>=11: t=Lz[-1] if WL[i].z<WL[other].z else Lz[0]; zz=(t[0]+t[1])/2      # smaller z is nearer to the viewer
    J[nm]=[(x2-size[0]/2)/k+ctr[0],hy-(y2-20)/k,zz,float(zf[y2,x2]-zb[y2,x2]),float(p.visibility)]; out[max(0,y2-4):y2+5,max(0,x2-4):x2+5]=[255,0,0] if nm.endswith('L') else [0,255,0]
def inside(p): return any(a-.01<=p[2]<=b+.01 for a,b in layers(p[0],p[1]))
def way(a,b): return sum(not inside(a+(b-a)*t) for t in np.linspace(.15,.95,12))
# crossed legs: whichever way from the knee to the ankle stays inside the leg is the right one
def choose(up,lo,base=None):
    C={}
    for s in 'LR':
        x,y=J[f'{lo}_{s}'][:2]; C[s]=[((a+b)/2,x+dx) for dx in (-.05,-.025,0,.025,.05) for a,b in layers(x+dx,y)] or [(J[f'{lo}_{s}'][2],x)]
    best=None
    for zl,xl in C['L']:
        for zr,xr in C['R']:
            c=0
            for s,z_,x_ in(('L',zl,xl),('R',zr,xr)): a=np.array(J[f'{up}_{s}'][:3]); b=np.array([x_,J[f'{lo}_{s}'][1],z_]); c+=way(a,b)+6*abs(np.linalg.norm(b-a)-.40)+4*abs(x_-J[f'{lo}_{s}'][0])
            if np.hypot(zl-zr,xl-xr)<.07: c+=6
            if best is None or c<best[0]: best=(c,zl,zr,xl,xr)
    J[lo+'_L'][2],J[lo+'_R'][2],J[lo+'_L'][0],J[lo+'_R'][0]=(float(q) for q in best[1:]); print(n,lo,'cost',round(best[0],2))
choose('knee','ankle')
for s in 'LR':      # the tip of the shoe: as far forward as the sole goes without a gap
    a=np.array(J['ankle_'+s][:3]); m=(V[:,1]<max(.10,a[1]-.02))&(abs(V[:,0]-a[0])<.075); zs=np.sort(V[m,2]); zs=zs[zs>a[2]-.03]; e=a[2]
    for q in zs:
        if q-e>.035 or q-a[2]>.26: break
        e=q
    t=m&(abs(V[:,2]-e)<.04); J['toe_'+s]=[float(V[t,0].mean()) if t.any() else a[0],float(V[t,1].min()+.02) if t.any() else .03,float(max(e,a[2]+.10))]+J['toe_'+s][3:]
np.savez(D+n+'_r.npz',V=V,T=z['T'],U=z['U']); json.dump(J,open(D+n+'.json','w')); Image.fromarray(out).save(D+n+'_j.png'); print(n,{a:[round(float(x),2) for x in b] for a,b in J.items() if a[:4] in('shou','wris','ankl','nose')})
