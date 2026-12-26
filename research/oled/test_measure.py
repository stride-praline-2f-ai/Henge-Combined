import contextlib,io,json,struct,tempfile,unittest
from pathlib import Path
from measure import classify,clip,model,report

class Frames(unittest.TestCase):
    def test_captures(self):
        with tempfile.TemporaryDirectory(dir='.') as tmp:
            base=Path(tmp)
            for space in ['P3','extended-sRGB','bounded-sRGB']:
                for linear in [True,False]:
                    for fmt in ['RGBA16F','BGRA8']:
                        if fmt=='BGRA8' and space=='extended-sRGB':
                            continue
                        colors=model(space,linear)
                        def packed(c,half):
                            if half:
                                return struct.pack('<4e',*c,1.)
                            return bytes([round(255*clip(x)) for x in c[::-1]]+[255])
                        for stage,half in [('src',fmt=='RGBA16F'),('post',False)]:
                            data=b''.join(b''.join(packed(c,half)*12 for c in colors[i:i+8])*12 for i in (0,8,16))
                            (base/stage).write_bytes(data)
                        frame=base/'test.json'
                        frame.write_text(json.dumps(dict(v=2,src_format=fmt,width=96,height=36,color_mode='encoded',files=dict(src='src',post='post'))))
                        with contextlib.redirect_stdout(io.StringIO()) as out:
                            name=report(frame,[0,96,6,18,30])
                        self.assertEqual(name,space+(' linear' if linear else ' encoded'))
                        self.assertLess(float(out.getvalue().split('byte codes ')[1].split()[0]),0.6)
            (base/'post').write_bytes(b'')
            with self.assertRaises(ValueError):
                report(frame,[0,96,6,18,30])
    def test_reject_garbage(self):
        self.assertEqual(classify([(0,0,0)]*24)[0],'inconclusive')
    def test_independent_gray(self):
        self.assertAlmostEqual(model('P3',True)[21][1],.2158605,places=6)
    def test_clamp_loses_red(self):
        samples=model('extended-sRGB',False)
        self.assertGreater(samples[8][0],1.09)
        self.assertLess(samples[8][1],-.22)
        self.assertEqual([round(255*clip(x)) for x in samples[8]], [round(255*x) for x in samples[0]])

if __name__=='__main__':
    unittest.main()
