import { ExecArgs } from "@medusajs/framework/types";
import { 
  ContainerRegistrationKeys, 
  Modules,
} from "@medusajs/framework/utils";

export default async function createAdminUser({ container }: ExecArgs): Promise<void> {
  const logger = container.resolve(ContainerRegistrationKeys.LOGGER);
  
  // Module services
  const userModuleService = container.resolve(Modules.USER);
  
  try {
    // Check if admin user already exists
    const existingUsers = await userModuleService.listUsers({ 
      email: "admin@example.com" 
    });
    
    if (existingUsers.length > 0) {
      logger.info("Admin user already exists");
      return;
    }
    
    // Create admin user
    const adminUser = await userModuleService.createUsers({
      email: "admin@example.com",
      password: "password123",
      first_name: "Admin",
      last_name: "User",
    });
    
    logger.info(`Created admin user: ${adminUser.id}`);
    logger.info(`Email: admin@example.com`);
    logger.info(`Password: password123`);
    
  } catch (error) {
    logger.error(`Error: ${error}`);
  }
}