from pathlib import Path
import sys
import unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"tools"))
from run_mednafen import acceptance

class AudioAcceptance(unittest.TestCase):
    def sample(self):
        return {"application_loaded":True,"runtime":{"status":4,"error":0,"ticks":1200},
                "sound":{"enabled":1,"ready":1,"error":0,"load_failures":0,"unknown":0,
                         "underruns_total":0,"music_starts":2,"effects":4,
                         "unsupported_controls":0,"duplicate_batches":0}}
    def test_missing_disabled_or_failed_backend_cannot_pass(self):
        for field,value in (("enabled",0),("ready",0),("error",1),("load_failures",1),
                            ("unknown",1),("underruns_total",1),("duplicate_batches",1),
                            ("music_starts",0),("effects",0)):
            s=self.sample();s["sound"][field]=value
            with self.subTest(field=field):
                self.assertFalse(acceptance([s],0,1200,False,True)["passed"])
        s=self.sample();del s["sound"]
        self.assertFalse(acceptance([s],0,1200,False,True)["passed"])
    def test_clean_playback_passes_with_explicit_control_qualification(self):
        s=self.sample()
        self.assertTrue(acceptance([s],0,1200,False,True)["passed"])
        s["sound"]["unsupported_controls"]=1
        result=acceptance([s],0,1200,False,True)
        self.assertTrue(result["passed"])
        self.assertEqual(result.get("qualifications",{}).get("unsupported_audio_controls"),1)
        self.assertFalse(result.get("qualifications",{}).get("all_audio_controls_implemented",True))

if __name__=="__main__":unittest.main()
