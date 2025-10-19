// export const buildPureDigit = (inputString: string | null | undefined): string => {
//     if (inputString === null || inputString === undefined) {
//         return "0";
//     }
//     // remove all characters except numbers, periods, and commas
//     let cleanedString = inputString.replace(/[^0-9.,]/g, '');
//
//     // change negative value to '0'
//     if (cleanedString === '-' || cleanedString === '') {
//         cleanedString = '0';
//     }
//
//     // remove initial zeros
//     cleanedString = cleanedString.replace(/^0+(\d)/, '$1');
//
//     //replace comma with a period
//     cleanedString = cleanedString.replace('.', ',');
//
//     // divide string into integer and decimal part
//     const [integerPart, decimalPart] = cleanedString.split(',');
//
//     // round the value to two decimal places
//     decimalPart !== undefined ? (cleanedString = `${integerPart}.${decimalPart.slice(0, 2)}`) : (cleanedString = `${integerPart}`);
//
//     return cleanedString;
// };

export const buildPureDigit = (inputString: string | null | undefined): string => {
    if (!inputString) {
        return "0";
    }

    // only digits
    let cleanedString = inputString.replace(/[^0-9]/g, "");

    if (cleanedString === "-" || cleanedString === "") {
        return "0";
    }

    // only one - 0
    cleanedString = cleanedString.replace(/^0+/, "");
    if (cleanedString === "") {
        cleanedString = "0";
    }

    return cleanedString;
};
