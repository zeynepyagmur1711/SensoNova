import { Globe, Check } from 'lucide-react';
import { useState } from 'react';

interface LanguageSelectionScreenProps {
  onComplete: (language: 'en' | 'tr') => void;
}

export default function LanguageSelectionScreen({ onComplete }: LanguageSelectionScreenProps) {
  const [selectedLanguage, setSelectedLanguage] = useState<'en' | 'tr'>('en');

  const handleContinue = () => {
    onComplete(selectedLanguage);
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-[#4a7c9e] to-[#6bb6a0] flex items-center justify-center px-6">
      <div className="w-full max-w-md">
        {/* Icon */}
        <div className="flex justify-center mb-8">
          <div className="w-20 h-20 rounded-3xl bg-white/20 backdrop-blur-sm flex items-center justify-center">
            <Globe className="w-10 h-10 text-white" />
          </div>
        </div>

        {/* Title */}
        <div className="text-center mb-12">
          <h1 className="text-3xl font-bold text-white mb-3">
            Choose Your Language
          </h1>
          <p className="text-white/80 text-lg">
            Dilinizi Seçin
          </p>
        </div>

        {/* Language Options */}
        <div className="space-y-4 mb-12">
          <button
            onClick={() => setSelectedLanguage('en')}
            className={`w-full p-6 rounded-2xl transition-all ${
              selectedLanguage === 'en'
                ? 'bg-white text-[#4a7c9e] shadow-xl scale-105'
                : 'bg-white/10 text-white border-2 border-white/30 hover:bg-white/20'
            }`}
          >
            <div className="flex items-center justify-between">
              <div className="text-left">
                <div className="text-2xl font-semibold mb-1">English</div>
                <div className={`text-sm ${selectedLanguage === 'en' ? 'text-[#4a7c9e]/70' : 'text-white/70'}`}>
                  United States
                </div>
              </div>
              {selectedLanguage === 'en' && (
                <div className="w-8 h-8 rounded-full bg-[#6bb6a0] flex items-center justify-center">
                  <Check className="w-5 h-5 text-white" />
                </div>
              )}
            </div>
          </button>

          <button
            onClick={() => setSelectedLanguage('tr')}
            className={`w-full p-6 rounded-2xl transition-all ${
              selectedLanguage === 'tr'
                ? 'bg-white text-[#4a7c9e] shadow-xl scale-105'
                : 'bg-white/10 text-white border-2 border-white/30 hover:bg-white/20'
            }`}
          >
            <div className="flex items-center justify-between">
              <div className="text-left">
                <div className="text-2xl font-semibold mb-1">Türkçe</div>
                <div className={`text-sm ${selectedLanguage === 'tr' ? 'text-[#4a7c9e]/70' : 'text-white/70'}`}>
                  Türkiye
                </div>
              </div>
              {selectedLanguage === 'tr' && (
                <div className="w-8 h-8 rounded-full bg-[#6bb6a0] flex items-center justify-center">
                  <Check className="w-5 h-5 text-white" />
                </div>
              )}
            </div>
          </button>
        </div>

        {/* Continue Button */}
        <button
          onClick={handleContinue}
          className="w-full bg-white text-[#4a7c9e] font-semibold py-4 px-6 rounded-2xl shadow-xl hover:shadow-2xl transition-all active:scale-95"
        >
          {selectedLanguage === 'en' ? 'Continue' : 'Devam Et'}
        </button>
      </div>
    </div>
  );
}
