import sys
import unittest
from pathlib import Path
import numpy as np

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools/audio'))

class ProbeGates(unittest.TestCase):
    def setUp(self):
        self.x=np.random.default_rng(1234).normal(size=1024)
        self.start=30
        self.native=np.r_[np.zeros(self.start),self.x,self.x,np.zeros(200)]
        self.assertTrue((ROOT/'tools/audio/validate_native.py').exists(),'Waveform acceptance must reject damaged native recordings')

    def gate(self,native,start,length):
        from validate_native import score_window
        template=np.tile(self.x,2)[start:start+length]
        return score_window(native,self.start+start,template,.995)['passed']

    def test_clean_tail_and_loop(self):
        self.assertTrue(self.gate(self.native,900,124))
        self.assertTrue(self.gate(self.native,1000,100))

    def test_silent_recording(self):
        self.assertFalse(self.gate(np.zeros_like(self.native),0,200))

    def test_missing_tail(self):
        x=self.native.copy();x[self.start+900:self.start+1024]=0
        self.assertFalse(self.gate(x,900,124))

    def test_inserted_samples(self):
        x=np.insert(self.native,self.start+600,[0]*11)
        self.assertFalse(self.gate(x,880,100))

    def test_wrong_loop_offset(self):
        x=self.native.copy();x[self.start+1024:self.start+2048]=np.roll(self.x,20)
        self.assertFalse(self.gate(x,990,150))
