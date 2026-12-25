import sys
from PIL import Image
a=[Image.open(x).convert('RGB').resize((960,540)) for x in sys.argv[2:]]
o=Image.new('RGB',(1920,540*((len(a)+1)//2)))
for i,x in enumerate(a): o.paste(x,(960*(i%2),540*(i//2)))
o.save(sys.argv[1],quality=90)
