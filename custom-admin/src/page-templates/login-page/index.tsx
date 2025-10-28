"use client"

import {Login} from "@components/auth";


export const LoginPageTemplate = () => {
    // const route = usePathname()
    // const searchParams = useSearchParams()
    // const router = useRouter()

  //  const [imageLoaded, setImageLoaded] = useState(false)

    // useEffect(() => {
    //     if (searchParams.has("view")) {
    //         const newParams = new URLSearchParams(searchParams)
    //         newParams.delete("view")
    //         router.replace(
    //             `${route}${newParams.toString() ? `?${newParams.toString()}` : ""}`,
    //             {scroll: false}
    //         )
    //     }
    // }, [searchParams, route, router])
    //
    // useEffect(() => {
    //     const image = new window.Image()
    //     image.src = "/account-block.jpg"
    //     image.onload = () => {
    //         setImageLoaded(true)
    //     }
    // }, [])

    return (
        <div className="flex justify-center items-center p-4 small:p-0 h-[calc(100vh-85px)] page-background">
            <Login/>
        </div>
    )
}