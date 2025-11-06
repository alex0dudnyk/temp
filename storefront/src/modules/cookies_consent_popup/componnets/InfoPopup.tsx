import React from "react"

interface InfoPopupProps {
  onClose: () => void
}

const InfoPopup: React.FC<InfoPopupProps> = ({ onClose }) => {
  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50">
      <div className="bg-white dark:bg-gray-800 rounded-lg p-8 max-w-lg w-full text-center shadow-lg">
        <h2 className="text-2xl font-bold mb-4">Global Privacy Control Detected</h2>
        <p className="mb-6">
            Your browser has Global Privacy Control (GPC) enabled, which means non-essential cookies are disabled by default.
            <br />
            You can learn more about this setting in our <a className="text-blue-500 underline" href="/privacy-policy" target="_blank">Cookie Policy</a>.
        </p>
        <button
          type="button"
          className="px-10 duration-200 h-10 bg-[#00D05D] hover:bg-[#00667B] text-[white] rounded-full"
          onClick={onClose}
        >
          Got it
        </button>
      </div>
    </div>
  )
}

export default InfoPopup
