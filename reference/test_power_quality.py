import math
import random
import unittest
from power_quality import analyze

class PowerQualityReferenceTests(unittest.TestCase):
    def test_harmonics(self):
        fs=6400
        v=[math.sqrt(2)*230*(math.sin(2*math.pi*50*i/fs)+
             .03*math.sin(2*math.pi*150*i/fs)+.01*math.sin(2*math.pi*250*i/fs))
           for i in range(fs)]
        events,thd=analyze(v,fs)
        self.assertEqual(events,[])
        self.assertAlmostEqual(thd,100*math.sqrt(.03**2+.01**2),delta=.1)
    def test_disturbances_with_noise(self):
        fs=6400; rng=random.Random(2026); v=[]
        for i in range(fs):
            t=i/fs
            scale=.65 if .25<=t<.4 else 1.25 if .5<=t<.65 else .02 if .72<=t<.82 else 1
            v.append(math.sqrt(2)*230*scale*math.sin(2*math.pi*50*t)+rng.gauss(0,1))
        events,_=analyze(v,fs)
        self.assertTrue({"sag","swell","interruption"} <= {e[0] for e in events})

if __name__=="__main__":
    unittest.main()
