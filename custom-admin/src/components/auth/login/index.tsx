"use client"

import {FC, useState} from "react";
import {Button, Flex, Heading, Input, Stack} from "@chakra-ui/react";
import {useRouter} from "next/navigation";
import {login} from "@lib/helpers/customer";


export const Login: FC = () => {
    const [email, setEmail] = useState('');
    const [password, setPassword] = useState('');
    const [loading, setLoading] = useState(false);
    const router = useRouter();

    const handleSubmit = async () => {
        setLoading(true);
        try {
            const requestData = {
                email,
                password,
            }
            await login(requestData)


            // await bootstrapPublishableKey();

            router.push('/');
        } catch (e) {
            console.error("error", e);
            window.alert('Login failed');
        } finally {
            setLoading(false);
        }
    };

    return (
        <Flex minH="100vh" align="center" justify="center">
            <Stack gap={4} width="sm">
                <Heading size="md" textAlign="center">
                    Admin Login
                </Heading>
                <Input
                    placeholder="Email"
                    type="email"
                    value={email}
                    onChange={(e) => setEmail(e.target.value)}
                />
                <Input
                    placeholder="Password"
                    type="password"
                    value={password}
                    onChange={(e) => setPassword(e.target.value)}
                />
                <Button loading={loading} onClick={handleSubmit} colorScheme="blue">
                    Login
                </Button>
            </Stack>
        </Flex>
    );
};