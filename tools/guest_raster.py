import numpy as np,sys
from PIL import Image
def view(V,T,U,tex,ang=0,size=(512,1024),flat=None):
    """orthographic picture from the front turned by ang; also depth"""
    c,s=np.cos(ang),np.sin(ang); P=V@np.array([[c,0,-s],[0,1,0],[s,0,c]]).T; lo,hi=V.min(0),V.max(0); k=(size[1]-40)/(hi[1]-lo[1]); ctr=(P.max(0)+P.min(0))/2
    X=np.stack([(P[:,0]-ctr[0])*k+size[0]/2,(hi[1]-P[:,1])*k+20],1); Z=P[:,2]; im=np.full((size[1],size[0],3),200,'u1'); zb=np.full(im.shape[:2],-1e9); t=np.asarray(tex)
    for f in range(len(T)):
        a,b,d=X[T[f]]; x0,y0=np.floor(np.minimum(np.minimum(a,b),d)).astype(int); x1,y1=np.ceil(np.maximum(np.maximum(a,b),d)).astype(int); den=(b[0]-a[0])*(d[1]-a[1])-(d[0]-a[0])*(b[1]-a[1])
        if abs(den)<1e-9: continue
        x0,y0=max(x0,0),max(y0,0); x1,y1=min(x1,size[0]-1),min(y1,size[1]-1); yy,xx=np.mgrid[y0:y1+1,x0:x1+1]; w1=((xx-a[0])*(d[1]-a[1])-(d[0]-a[0])*(yy-a[1]))/den; w2=((b[0]-a[0])*(yy-a[1])-(xx-a[0])*(b[1]-a[1]))/den; w0=1-w1-w2; q=(w0>=-.01)&(w1>=-.01)&(w2>=-.01)
        if not q.any(): continue
        z=w0*Z[T[f,0]]+w1*Z[T[f,1]]+w2*Z[T[f,2]]; yy,xx=yy[q],xx[q]; z=z[q]; m=z>zb[yy,xx]; yy,xx=yy[m],xx[m]; zb[yy,xx]=z[m]; u=w0[q][m][:,None]*U[3*f]+w1[q][m][:,None]*U[3*f+1]+w2[q][m][:,None]*U[3*f+2]; u=u%1; im[yy,xx]=t[((1-u[:,1])*(t.shape[0]-1)).astype(int),(u[:,0]*(t.shape[1]-1)).astype(int)][:,:3]
    return im,(k,ctr,hi[1],size),zb
