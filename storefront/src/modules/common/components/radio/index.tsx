const Radio = ({
  checked,
  "data-testid": dataTestId,
  disabled,
}: {
  checked: boolean
  "data-testid"?: string
  disabled?: boolean
}) => {
  return (
    <>
      <button
        type="button"
        role="radio"
        aria-checked="true"
        data-state={checked ? "checked" : "unchecked"}
        className="group relative flex h-5 w-5 items-center justify-center outline-none bg-[transparent] !bg-[transparent]"
        data-testid={dataTestId || "radio-button"}
        disabled={disabled}
      >
        <div className="group-disabled:!shadow-borders-base flex h-[14px] w-[14px] items-center justify-center rounded-full transition-all bg-[transparent] !bg-[transparent] border border-ui-border-base group-data-[state=checked]:!border-[#00D05D] border">
          {checked && (
            <span
              data-state="checked"
              className="group flex items-center justify-center"
            >
              <div className="rounded-full h-[6px] w-[6px] bg-[#00D05D]"></div>
            </span>
          )}
        </div>
      </button>
    </>
  )
}

export default Radio
